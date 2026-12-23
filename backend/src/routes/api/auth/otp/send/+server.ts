import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function isRateLimited(error: { status?: number; message?: string }): boolean {
	const msg = (error.message ?? '').toLowerCase();
	return (
		error.status === 429 ||
		msg.includes('rate limit') ||
		msg.includes('too many') ||
		msg.includes('for security purposes')
	);
}

export const POST: RequestHandler = async ({ request, locals }) => {
	if (!locals.supabase) {
		return json({ error: 'send_failed' }, { status: 503, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'invalid_email' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const email = typeof body.email === 'string' ? body.email.trim() : '';
	if (!EMAIL_REGEX.test(email)) {
		return json({ error: 'invalid_email' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const { error } = await locals.supabase.auth.signInWithOtp({
		email,
		options: {
			shouldCreateUser: true,
			data: { locale: locals.locale }
		}
	});

	if (error) {
		console.error('[auth/otp/send] signInWithOtp failed', {
			status: error.status,
			code: error.code,
			message: error.message
		});
		if (isRateLimited(error)) {
			return json({ error: 'rate_limited' }, { status: 429, headers: NO_STORE_HEADERS });
		}
		return json({ error: 'send_failed' }, { status: 500, headers: NO_STORE_HEADERS });
	}

	return json({ ok: true }, { headers: NO_STORE_HEADERS });
};
