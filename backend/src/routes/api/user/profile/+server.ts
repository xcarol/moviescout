import { updateProfileVisibility } from '$lib/server/community/community-repo';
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

	if (typeof body.isPublic !== 'boolean') {
		return json({ error: 'Invalid isPublic value' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await updateProfileVisibility(locals.supabase, locals.user.id, body.isPublic);
		return json({ ok: true, isPublic: body.isPublic }, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to update profile visibility' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
};
