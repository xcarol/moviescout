import type { Handle, RequestEvent } from '@sveltejs/kit';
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
import type { UserProfile } from '$lib/types/user';

interface AuthContext {
	user: App.Locals['user'];
	profile: App.Locals['profile'];
}

// eslint-disable-next-line @typescript-eslint/no-redundant-type-constituents -- Codacy resolves $lib types to any
function mapProfileRow(profileRow: unknown, fallbackId: string): UserProfile | null {
	if (!profileRow || typeof profileRow !== 'object') return null;
	const row = profileRow as Record<string, unknown>;
	return {
		id: String(row.id ?? fallbackId),
		username: String(row.username ?? '').trim(),
		avatarUrl: String(row.avatar_url ?? '').trim(),
		providersString: String(row.providers_string ?? '').trim(),
		isPublic: Boolean(row.is_public)
	};
}

function buildAuthUser(
	user: { id: string; email?: string; user_metadata?: unknown },
	profile: App.Locals['profile']
): NonNullable<App.Locals['user']> {
	const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
	const metaName = String(meta.full_name ?? meta.name ?? '').trim();
	const metaAvatar = String(meta.avatar_url ?? meta.picture ?? '').trim();
	return {
		id: user.id,
		email: user.email ?? '',
		displayName: profile?.username || metaName,
		avatarUrl: profile?.avatarUrl || metaAvatar
	};
}

async function loadAuthContext(event: RequestEvent, supabase: App.Locals['supabase']): Promise<AuthContext> {
	const hasSupabaseCookies =
		supabase !== null && event.cookies.getAll().some((cookie) => cookie.name.startsWith('sb-'));
	if (!supabase || !hasSupabaseCookies) {
		return { user: null, profile: null };
	}

	try {
		const {
			data: { user },
			error: userError
		} = await supabase.auth.getUser();
		if (userError || !user) {
			return { user: null, profile: null };
		}

		const { data: profileRow } = await supabase
			.from('profiles')
			.select('id, username, avatar_url, providers_string, is_public')
			.eq('id', user.id)
			.maybeSingle();

		const profile = mapProfileRow(profileRow, user.id);
		return { user: buildAuthUser(user, profile), profile };
	} catch {
		return { user: null, profile: null };
	}
}

function hasCustomPreferences(
	event: RequestEvent,
	hasAuthUser: boolean,
	rawProvidersCookie: string | undefined,
	rawDiscoverCookie: string | undefined,
	rawCommunityCookie: string | undefined
): boolean {
	return Boolean(
		hasAuthUser ||
			event.cookies.get(LANG_COOKIE_NAME) ||
			event.cookies.get(REGION_COOKIE_NAME) ||
			rawProvidersCookie ||
			rawDiscoverCookie ||
			rawCommunityCookie !== undefined ||
			event.url.searchParams.get('lang') ||
			event.url.searchParams.get('region')
	);
}

function applyCacheControl(event: RequestEvent, response: Response, isPersonalized: boolean): void {
	if (event.url.pathname.startsWith('/api/') || response.headers.has('cache-control')) {
		return;
	}
	if (isPersonalized) {
		response.headers.set('cache-control', 'private, no-store');
		return;
	}
	const isHtml = response.headers.get('content-type')?.includes('text/html');
	if (response.status === 200 && isHtml) {
		response.headers.set(
			'cache-control',
			'public, s-maxage=1800, stale-while-revalidate=86400'
		);
		response.headers.append('vary', 'Accept-Language');
	}
}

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
	const { user: authUser, profile: userProfile } = await loadAuthContext(event, supabase);

	const rawProvidersCookie = event.cookies.get(PROVIDERS_COOKIE_NAME);
	const rawDiscoverCookie = event.cookies.get(DISCOVER_COOKIE_NAME);
	const rawCommunityCookie = event.cookies.get(COMMUNITY_TAB_COOKIE_NAME);
	const providerSource =
		userProfile && userProfile.providersString.length > 0
			? userProfile.providersString
			: rawProvidersCookie;
	const hasCustomPrefs = hasCustomPreferences(
		event,
		Boolean(authUser),
		rawProvidersCookie,
		rawDiscoverCookie,
		rawCommunityCookie
	);

	event.locals.supabase = supabase;
	event.locals.user = authUser;
	event.locals.profile = userProfile;
	event.locals.locale = locale;
	event.locals.region = region;
	event.locals.detectedRegion = detectedRegion;
	event.locals.hasManualRegion = Boolean(regionOverride);
	event.locals.providerIds = parseProvidersCookie(providerSource);
	event.locals.discoverPrefs = parseDiscoveryCookie(rawDiscoverCookie);
	event.locals.showCommunityTab = rawCommunityCookie !== '0';
	event.locals.hasCustomPrefs = hasCustomPrefs;

	const response = await resolve(event, {
		transformPageChunk: ({ html }) => html.replace('%lang%', locale),
		filterSerializedResponseHeaders: (name) =>
			name === 'content-range' || name === 'x-supabase-api-version'
	});

	applyCacheControl(event, response, Boolean(authUser || hasCustomPrefs));
	return response;
};
