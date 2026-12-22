import { redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	clearTmdbRequestCookie,
	exchangeTmdbTokens,
	readTmdbRequestCookie,
	setTmdbSessionCookie
} from '$lib/server/import/tmdb-oauth';

export const GET: RequestHandler = async ({ url, cookies, locals }) => {
	if (!locals.user) {
		redirect(302, '/login?next=/settings/import/tmdb');
	}

	const requestCookie = await readTmdbRequestCookie(cookies, locals.user.id);
	clearTmdbRequestCookie(cookies);

	if (!requestCookie) {
		redirect(302, '/settings/import/tmdb?error=1');
	}

	try {
		const session = await exchangeTmdbTokens(requestCookie.requestToken);
		await setTmdbSessionCookie(cookies, locals.user.id, session, url.protocol === 'https:');
	} catch {
		redirect(302, '/settings/import/tmdb?error=1');
	}

	redirect(302, '/settings/import/tmdb');
};
