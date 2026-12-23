import type { Handle } from '@sveltejs/kit';
import {
	COMMUNITY_TAB_COOKIE_NAME,
	DISCOVER_COOKIE_NAME,
	LANG_COOKIE_NAME,
	PROVIDERS_COOKIE_NAME,
	REGION_COOKIE_NAME
} from '$lib/constants/app';
import { parseDiscoveryCookie, parseProvidersCookie } from '$lib/constants/discovery';
import { resolveLocale, resolveRegion } from '$lib/i18n';
import { createSupabaseServerClient } from '$lib/server/core/supabase';
import type { AuthUser, UserProfile } from '$lib/types/user';

// eslint-disable-next-line xss/no-mixed-html -- resolveLocale returns a strictly allowlisted SupportedLocale
export const handle: Handle = async ({ event, resolve }) => {
	const langOverride = event.url.searchParams.get('lang') || event.cookies.get(LANG_COOKIE_NAME);
	const regionOverride =
		event.url.searchParams.get('region') || event.cookies.get(REGION_COOKIE_NAME);

	const locale = resolveLocale(event.request.headers.get('accept-language'), langOverride);
	const ipCountry = event.request.headers.get('x-vercel-ip-country');
	const detectedRegion = resolveRegion(ipCountry, locale, null);
	const region = resolveRegion(ipCountry, locale, regionOverride);

	const supabase = createSupabaseServerClient(event.cookies);
	/* eslint-disable @typescript-eslint/no-redundant-type-constituents -- Codacy resolves $lib types to any */
	let authUser: AuthUser | null = null;
	let userProfile: UserProfile | null = null;
	/* eslint-enable @typescript-eslint/no-redundant-type-constituents */

	const hasSupabaseCookies =
		supabase !== null && event.cookies.getAll().some((cookie) => cookie.name.startsWith('sb-'));

	if (supabase && hasSupabaseCookies) {
		try {
			const {
				data: { user },
				error: userError
			} = await supabase.auth.getUser();

			if (!userError && user) {
				const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
				const metaName = String(meta.full_name ?? meta.name ?? '').trim();
				const metaAvatar = String(meta.avatar_url ?? meta.picture ?? '').trim();

				const { data: profileRow } = await supabase
					.from('profiles')
					.select('id, username, avatar_url, providers_string, is_public')
					.eq('id', user.id)
					.maybeSingle();

				if (profileRow) {
					const row = profileRow as Record<string, unknown>;
					userProfile = {
						id: String(row.id ?? user.id),
						username: String(row.username ?? '').trim(),
						avatarUrl: String(row.avatar_url ?? '').trim(),
						providersString: String(row.providers_string ?? '').trim(),
						isPublic: Boolean(row.is_public)
					};
				}

				authUser = {
					id: user.id,
					email: user.email ?? '',
					displayName: userProfile?.username || metaName,
					avatarUrl: userProfile?.avatarUrl || metaAvatar
				};
			}
		} catch {
			authUser = null;
			userProfile = null;
		}
	}

	const rawProvidersCookie = event.cookies.get(PROVIDERS_COOKIE_NAME);
	const rawDiscoverCookie = event.cookies.get(DISCOVER_COOKIE_NAME);
	const rawCommunityCookie = event.cookies.get(COMMUNITY_TAB_COOKIE_NAME);
	const showCommunityTab = rawCommunityCookie !== '0';

	const providerSource =
		userProfile && userProfile.providersString.length > 0
			? userProfile.providersString
			: rawProvidersCookie;

	const providerIds = parseProvidersCookie(providerSource);
	const discoverPrefs = parseDiscoveryCookie(rawDiscoverCookie);

	const hasCustomPrefs = Boolean(
		authUser ||
			event.cookies.get(LANG_COOKIE_NAME) ||
			event.cookies.get(REGION_COOKIE_NAME) ||
			rawProvidersCookie ||
			rawDiscoverCookie ||
			rawCommunityCookie !== undefined ||
			event.url.searchParams.get('lang') ||
			event.url.searchParams.get('region')
	);

	event.locals.supabase = supabase;
	event.locals.user = authUser;
	event.locals.profile = userProfile;
	event.locals.locale = locale;
	event.locals.region = region;
	event.locals.detectedRegion = detectedRegion;
	event.locals.hasManualRegion = Boolean(regionOverride);
	event.locals.providerIds = providerIds;
	event.locals.discoverPrefs = discoverPrefs;
	event.locals.showCommunityTab = showCommunityTab;
	event.locals.hasCustomPrefs = hasCustomPrefs;

	const response = await resolve(event, {
		transformPageChunk: ({ html }) => html.replace('%lang%', locale),
		filterSerializedResponseHeaders: (name) =>
			name === 'content-range' || name === 'x-supabase-api-version'
	});

	if (!event.url.pathname.startsWith('/api/') && !response.headers.has('cache-control')) {
		const isHtml = response.headers.get('content-type')?.includes('text/html');
		if (authUser || hasCustomPrefs) {
			response.headers.set('cache-control', 'private, no-store');
		} else if (response.status === 200 && isHtml) {
			response.headers.set(
				'cache-control',
				'public, s-maxage=1800, stale-while-revalidate=86400'
			);
			response.headers.append('vary', 'Accept-Language');
		}
	}

	return response;
};
