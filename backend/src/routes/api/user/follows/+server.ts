import {
	fetchFollowingUsers,
	followUser,
	isValidUuid,
	unfollowUser
} from '$lib/server/community/community-repo';
import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

export const GET: RequestHandler = async ({ locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	try {
		const users = await fetchFollowingUsers(locals.supabase, locals.user.id);
		return json({ users }, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to fetch following users' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
};

export const POST: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const targetUserId = typeof body.targetUserId === 'string' ? body.targetUserId.trim() : '';
	if (!isValidUuid(targetUserId) || targetUserId === locals.user.id) {
		return json({ error: 'Invalid targetUserId' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await followUser(locals.supabase, locals.user.id, targetUserId);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to follow user' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};

export const DELETE: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const targetUserId = typeof body.targetUserId === 'string' ? body.targetUserId.trim() : '';
	if (!isValidUuid(targetUserId)) {
		return json({ error: 'Invalid targetUserId' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await unfollowUser(locals.supabase, locals.user.id, targetUserId);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to unfollow user' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
