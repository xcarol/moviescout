import type { Cookies } from '@sveltejs/kit';
import type { SupabaseClient, User } from '@supabase/supabase-js';
import {
	PREFERENCE_COOKIE_MAX_AGE_SECONDS,
	PROVIDERS_COOKIE_NAME
} from '$lib/constants/app';
import { parseProvidersCookie, serializeProvidersCookie } from '$lib/constants/discovery';

export function getDefaultUsernameFromUser(user: User): string {
	const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
	const fullName = String(meta.full_name ?? '').trim();
	if (fullName) return fullName;
	const name = String(meta.name ?? '').trim();
	if (name) return name;
	const email = String(user.email ?? '').trim();
	if (email.includes('@')) {
		const localPart = email.split('@')[0]?.trim() ?? '';
		if (localPart) return localPart;
	}
	return '';
}

export async function syncUserProfileOnSignIn({
	supabase,
	user,
	cookies,
	isHttps,
	locale
}: {
	supabase: SupabaseClient;
	user: User;
	cookies: Cookies;
	isHttps: boolean;
	locale?: string;
}): Promise<void> {
	const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
	const displayName = getDefaultUsernameFromUser(user);
	const avatarUrl = String(meta.avatar_url ?? meta.picture ?? '').trim();

	if (locale && String(meta.locale ?? '').trim() !== locale) {
		try {
			await supabase.auth.updateUser({ data: { locale } });
		} catch {
			// Locale metadata sync failure should not block sign-in.
		}
	}

	const guestProviderIds = parseProvidersCookie(cookies.get(PROVIDERS_COOKIE_NAME));
	const cookieOptions = {
		path: '/',
		sameSite: 'lax' as const,
		maxAge: PREFERENCE_COOKIE_MAX_AGE_SECONDS,
		httpOnly: false,
		secure: isHttps
	};

	const { data: existingProfile } = await supabase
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
			await supabase.from('profiles').update(updates).eq('id', user.id);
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
		await supabase.from('profiles').upsert(newProfile);
	}
}
