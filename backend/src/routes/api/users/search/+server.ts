import { searchPublicUsers } from '$lib/server/community/community-repo';
import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

export const GET: RequestHandler = async ({ url, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	const query = url.searchParams.get('q')?.trim() ?? '';
	if (!query) {
		return json({ users: [] }, { headers: NO_STORE_HEADERS });
	}

	try {
		const users = await searchPublicUsers(locals.supabase, query, locals.user.id);
		return json({ users }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to search users' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
