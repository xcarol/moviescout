import { redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	PREFERENCE_COOKIE_MAX_AGE_SECONDS,
	PROVIDERS_COOKIE_NAME
} from '$lib/constants/app';
import { parseProvidersCookie, serializeProvidersCookie } from '$lib/constants/discovery';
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

	const user = data.user;
	const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
	const displayName = String(meta.full_name ?? meta.name ?? '').trim();
	const avatarUrl = String(meta.avatar_url ?? meta.picture ?? '').trim();

	const guestProviderIds = parseProvidersCookie(cookies.get(PROVIDERS_COOKIE_NAME));
	const cookieOptions = {
		path: '/',
		sameSite: 'lax' as const,
		maxAge: PREFERENCE_COOKIE_MAX_AGE_SECONDS,
		httpOnly: false,
		secure: url.protocol === 'https:'
	};

	try {
		const { data: existingProfile } = await locals.supabase
			.from('profiles')
			.select('id, username, avatar_url, providers_string, is_public')
			.eq('id', user.id)
			.maybeSingle();

		if (existingProfile) {
			const row = existingProfile as Record<string, unknown>;
			const currentUsername = String(row.username ?? '').trim();
			const currentAvatar = String(row.avatar_url ?? '').trim();
			const cloudProvidersRaw = String(row.providers_string ?? '').trim();
			const cloudProviderIds = parseProvidersCookie(cloudProvidersRaw);

			const updates: Record<string, unknown> = {};
			if (!currentUsername && displayName) {
				updates.username = displayName;
			}
			if (!currentAvatar && avatarUrl) {
				updates.avatar_url = avatarUrl;
			}

			if (cloudProviderIds.length > 0) {
				cookies.set(
					PROVIDERS_COOKIE_NAME,
					serializeProvidersCookie(cloudProviderIds),
					cookieOptions
				);
			} else if (guestProviderIds.length > 0) {
				updates.providers_string = serializeProvidersCookie(guestProviderIds);
			}

			if (Object.keys(updates).length > 0) {
				await locals.supabase.from('profiles').update(updates).eq('id', user.id);
			}
		} else {
			const newProfile: Record<string, unknown> = {
				id: user.id,
				username: displayName,
				avatar_url: avatarUrl,
				is_public: false
			};
			if (guestProviderIds.length > 0) {
				newProfile.providers_string = serializeProvidersCookie(guestProviderIds);
			}
			await locals.supabase.from('profiles').upsert(newProfile);
		}
	} catch {
		// Profile upsert failure should not block authenticated redirect.
	}

	redirect(303, next);
};
