import { redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { syncUserProfileOnSignIn } from '$lib/server/community/profile-sync';
import { sanitizeNextPath } from '$lib/server/core/routing';

export const GET: RequestHandler = async ({ url, cookies, locals }) => {
	const code = url.searchParams.get('code');
	const next = sanitizeNextPath(url.searchParams.get('next'), '/watchlist');

	if (!code || !locals.supabase) {
		redirect(303, `/login?error=1&next=${encodeURIComponent(next)}`);
	}

	const { data, error } = await locals.supabase.auth.exchangeCodeForSession(code);
	if (error || !data.user) {
		redirect(303, `/login?error=1&next=${encodeURIComponent(next)}`);
	}

	try {
		await syncUserProfileOnSignIn({
			supabase: locals.supabase,
			user: data.user,
			cookies,
			isHttps: url.protocol === 'https:',
			locale: locals.locale
		});
	} catch {
		// Profile sync failure should not block authenticated redirect.
	}

	redirect(303, next);
};
