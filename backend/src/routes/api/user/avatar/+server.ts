import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };
const AVATAR_BUCKET = 'avatars';
const MAX_AVATAR_BYTES = 204800;
const AVATAR_EXTENSIONS = ['webp', 'png', 'jpg'] as const;

type AvatarFormat = {
	extension: (typeof AVATAR_EXTENSIONS)[number];
	contentType: 'image/webp' | 'image/png' | 'image/jpeg';
};

function detectImageFormat(bytes: Uint8Array): AvatarFormat | null {
	if (bytes.length < 12) return null;

	// PNG signature
	if (
		bytes[0] === 0x89 &&
		bytes[1] === 0x50 &&
		bytes[2] === 0x4e &&
		bytes[3] === 0x47
	) {
		return { extension: 'png', contentType: 'image/png' };
	}

	// JPEG signature
	if (bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
		return { extension: 'jpg', contentType: 'image/jpeg' };
	}

	// WebP signature: RIFF....WEBP
	if (
		bytes[0] === 0x52 &&
		bytes[1] === 0x49 &&
		bytes[2] === 0x46 &&
		bytes[3] === 0x46 &&
		bytes[8] === 0x57 &&
		bytes[9] === 0x45 &&
		bytes[10] === 0x42 &&
		bytes[11] === 0x50
	) {
		return { extension: 'webp', contentType: 'image/webp' };
	}

	return null;
}

export const POST: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let formData: FormData;
	try {
		formData = await request.formData();
	} catch {
		return json({ error: 'invalid_payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const file = formData.get('file');
	if (!(file instanceof File) || file.size === 0) {
		return json({ error: 'invalid_file' }, { status: 400, headers: NO_STORE_HEADERS });
	}
	if (file.size > MAX_AVATAR_BYTES) {
		return json({ error: 'file_too_large' }, { status: 413, headers: NO_STORE_HEADERS });
	}

	const bytes = new Uint8Array(await file.arrayBuffer());
	const format = detectImageFormat(bytes);
	if (!format) {
		return json({ error: 'invalid_type' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const userId = locals.user.id;
	const objectPath = `${userId}/avatar.${format.extension}`;

	const { error: uploadError } = await locals.supabase.storage
		.from(AVATAR_BUCKET)
		.upload(objectPath, bytes, {
			upsert: true,
			cacheControl: '31536000',
			contentType: format.contentType
		});

	if (uploadError) {
		console.error('[user/avatar] upload failed', { message: uploadError.message });
		return json({ error: 'upload_failed' }, { status: 500, headers: NO_STORE_HEADERS });
	}

	const { data: urlData } = locals.supabase.storage.from(AVATAR_BUCKET).getPublicUrl(objectPath);
	const publicUrl = `${urlData.publicUrl}?v=${Date.now()}`;

	const { error: profileError } = await locals.supabase
		.from('profiles')
		.update({ avatar_url: publicUrl })
		.eq('id', userId);

	if (profileError) {
		console.error('[user/avatar] profile update failed', { message: profileError.message });
		return json({ error: 'profile_update_failed' }, { status: 500, headers: NO_STORE_HEADERS });
	}

	const stalePaths = AVATAR_EXTENSIONS.filter((ext) => ext !== format.extension).map(
		(ext) => `${userId}/avatar.${ext}`
	);
	if (stalePaths.length > 0) {
		await locals.supabase.storage.from(AVATAR_BUCKET).remove(stalePaths).catch(() => {});
	}

	return json({ ok: true, avatarUrl: publicUrl }, { headers: NO_STORE_HEADERS });
};

export const DELETE: RequestHandler = async ({ locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	const userId = locals.user.id;
	const paths = AVATAR_EXTENSIONS.map((ext) => `${userId}/avatar.${ext}`);
	await locals.supabase.storage.from(AVATAR_BUCKET).remove(paths).catch(() => {});

	const { error: profileError } = await locals.supabase
		.from('profiles')
		.update({ avatar_url: '' })
		.eq('id', userId);

	if (profileError) {
		return json({ error: 'profile_update_failed' }, { status: 500, headers: NO_STORE_HEADERS });
	}

	return json({ ok: true, avatarUrl: '' }, { headers: NO_STORE_HEADERS });
};
