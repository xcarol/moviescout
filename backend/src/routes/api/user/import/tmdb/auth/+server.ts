import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	clearTmdbRequestCookie,
	clearTmdbSessionCookie,
	createTmdbRequestToken,
	readTmdbSessionCookie,
	revokeTmdbSession,
	setTmdbRequestCookie
} from '$lib/server/import/tmdb-oauth';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

export const POST: RequestHandler = async ({ url, cookies, locals }) => {
	if (!locals.user) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	try {
		const redirectTo = `${url.origin}/auth/tmdb/callback`;
		const { requestToken, authUrl } = await createTmdbRequestToken(redirectTo);
		await setTmdbRequestCookie(cookies, locals.user.id, requestToken, url.protocol === 'https:');
		return json({ authUrl }, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to start TMDB authorization' },
			{ status: 502, headers: NO_STORE_HEADERS }
		);
	}
};

export const DELETE: RequestHandler = async ({ cookies, locals }) => {
	if (!locals.user) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	const session = await readTmdbSessionCookie(cookies, locals.user.id);
	clearTmdbRequestCookie(cookies);
	clearTmdbSessionCookie(cookies);

	if (session) {
		await revokeTmdbSession(session);
	}

	return json({ ok: true }, { headers: NO_STORE_HEADERS });
};
