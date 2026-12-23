import {
	isValidUsername,
	updateProfileUsername,
	updateProfileVisibility
} from '$lib/server/community/community-repo';
import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

export const PATCH: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const hasIsPublic = 'isPublic' in body;
	const hasUsername = 'username' in body;

	if (!hasIsPublic && !hasUsername) {
		return json({ error: 'No valid fields provided' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	if (hasIsPublic && typeof body.isPublic !== 'boolean') {
		return json({ error: 'Invalid isPublic value' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	let trimmedUsername: string | undefined;
	if (hasUsername) {
		if (typeof body.username !== 'string' || !isValidUsername(body.username)) {
			return json({ error: 'Invalid username value' }, { status: 400, headers: NO_STORE_HEADERS });
		}
		trimmedUsername = body.username.trim();
	}

	try {
		const result: Record<string, unknown> = { ok: true };
		if (hasIsPublic) {
			await updateProfileVisibility(locals.supabase, locals.user.id, body.isPublic as boolean);
			result.isPublic = body.isPublic;
		}
		if (trimmedUsername !== undefined) {
			await updateProfileUsername(locals.supabase, locals.user.id, trimmedUsername);
			result.username = trimmedUsername;
		}
		return json(result, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to update profile' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
};
