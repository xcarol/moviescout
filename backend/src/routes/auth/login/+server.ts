import { redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { sanitizeNextPath } from '$lib/server/core/routing';

const startGoogleOAuth: RequestHandler = async ({ url, locals }) => {
	const next = sanitizeNextPath(url.searchParams.get('next'), '/watchlist');

	if (locals.user) {
		redirect(303, next);
	}

	if (!locals.supabase) {
		redirect(303, `/login?error=1&next=${encodeURIComponent(next)}`);
	}

	const redirectTo = `${url.origin}/auth/callback?next=${encodeURIComponent(next)}`;
	const { data, error } = await locals.supabase.auth.signInWithOAuth({
		provider: 'google',
		options: {
			redirectTo
		}
	});

	if (error || !data?.url) {
		redirect(303, `/login?error=1&next=${encodeURIComponent(next)}`);
	}

	redirect(303, data.url);
};

export const GET = startGoogleOAuth;
export const POST = startGoogleOAuth;
