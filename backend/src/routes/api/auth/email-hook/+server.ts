import { env } from '$env/dynamic/private';
import { waitUntil } from '@vercel/functions';
import { DEFAULT_LOCALE, normalizeLocaleTag } from '$lib/i18n';
import {
	isEmailProviderConfigured,
	renderOtpEmail,
	sendAuthEmail
} from '$lib/server/auth/otp-email';
import { verifyStandardWebhookSignature } from '$lib/server/auth/webhook';
import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

interface SupabaseEmailHookPayload {
	user?: {
		email?: string;
		new_email?: string;
		user_metadata?: Record<string, unknown>;
	};
	email_data?: {
		token?: string;
		token_new?: string;
		email_action_type?: string;
	};
}

export const POST: RequestHandler = async ({ request }) => {
	const secret = env.SUPABASE_AUTH_HOOK_SECRET?.trim();
	if (!secret) {
		console.error('[auth/email-hook] SUPABASE_AUTH_HOOK_SECRET is not configured');
		return json({ error: 'hook_not_configured' }, { status: 503, headers: NO_STORE_HEADERS });
	}

	const rawBody = await request.text();
	const validSignature = await verifyStandardWebhookSignature({
		rawBody,
		headers: request.headers,
		secret
	});

	if (!validSignature) {
		console.error('[auth/email-hook] Invalid webhook signature');
		return json({ error: 'invalid_signature' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let payload: SupabaseEmailHookPayload;
	try {
		payload = JSON.parse(rawBody) as SupabaseEmailHookPayload;
	} catch {
		return json({ error: 'invalid_payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const user = payload.user;
	const emailData = payload.email_data;
	const rawLocale =
		user?.user_metadata && typeof user.user_metadata.locale === 'string'
			? user.user_metadata.locale
			: null;
	const locale = normalizeLocaleTag(rawLocale) ?? DEFAULT_LOCALE;

	const deliveries: Array<{ to: string; code: string }> = [];
	const actionType = emailData?.email_action_type ?? '';
	const userEmail = user?.email?.trim() ?? '';
	const newEmail = user?.new_email?.trim() ?? '';
	const token = emailData?.token?.trim() ?? '';
	const tokenNew = emailData?.token_new?.trim() ?? '';

	if (actionType === 'email_change' && newEmail) {
		// Supabase assigns `token` to the new address and `token_new` to the current one.
		if (token) deliveries.push({ to: newEmail, code: token });
		if (tokenNew && userEmail) deliveries.push({ to: userEmail, code: tokenNew });
	} else if (userEmail && token) {
		deliveries.push({ to: userEmail, code: token });
	}

	if (deliveries.length === 0) {
		console.error('[auth/email-hook] Missing recipient or token', { actionType });
		return json({ error: 'missing_recipient_or_token' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	if (!isEmailProviderConfigured()) {
		console.error('[auth/email-hook] SMTP environment variables are not configured');
		return json({ error: 'email_provider_not_configured' }, { status: 503, headers: NO_STORE_HEADERS });
	}

	const sendPromise = Promise.all(
		deliveries.map(({ to, code }) => sendAuthEmail({ to, email: renderOtpEmail(locale, code) }))
	).catch((error: unknown) => {
		const code =
			error && typeof error === 'object' && 'code' in error
				? String((error as { code?: unknown }).code)
				: undefined;
		const message = error instanceof Error ? error.message : String(error);
		console.error('[auth/email-hook] Failed to send email', { actionType, locale, code, message });
	});

	waitUntil(sendPromise);
	return json({}, { headers: NO_STORE_HEADERS });
};
