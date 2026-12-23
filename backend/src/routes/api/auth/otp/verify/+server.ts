import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { syncUserProfileOnSignIn } from '$lib/server/community/profile-sync';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const OTP_REGEX = /^\d{8}$/;

function isRateLimited(error: { status?: number; message?: string }): boolean {
	const msg = (error.message ?? '').toLowerCase();
	return (
		error.status === 429 ||
		msg.includes('rate limit') ||
		msg.includes('too many') ||
		msg.includes('for security purposes')
	);
}

export const POST: RequestHandler = async ({ request, url, cookies, locals }) => {
	if (!locals.supabase) {
		return json({ error: 'verify_failed' }, { status: 503, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'invalid_code' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const email = typeof body.email === 'string' ? body.email.trim() : '';
	const token = typeof body.token === 'string' ? body.token.trim() : '';

	if (!EMAIL_REGEX.test(email)) {
		return json({ error: 'invalid_email' }, { status: 400, headers: NO_STORE_HEADERS });
	}
	if (!OTP_REGEX.test(token)) {
		return json({ error: 'invalid_code' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const { data, error } = await locals.supabase.auth.verifyOtp({
		email,
		token,
		type: 'email'
	});

	if (error || !data.user) {
		if (error && isRateLimited(error)) {
			return json({ error: 'rate_limited' }, { status: 429, headers: NO_STORE_HEADERS });
		}
		return json({ error: 'invalid_code' }, { status: 400, headers: NO_STORE_HEADERS });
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
		// Profile sync failure should not block authenticated response.
	}

	return json({ ok: true }, { headers: NO_STORE_HEADERS });
};
