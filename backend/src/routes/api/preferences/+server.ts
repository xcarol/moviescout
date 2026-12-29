import { json, type Cookies } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	COMMUNITY_TAB_COOKIE_NAME,
	DISCOVER_COOKIE_NAME,
	LANG_COOKIE_NAME,
	PREFERENCE_COOKIE_MAX_AGE_SECONDS,
	PROVIDERS_COOKIE_NAME,
	REGION_COOKIE_NAME
} from '$lib/constants/app';
import {
	isDefaultDiscoveryOptions,
	sanitizeDiscoveryOptions,
	serializeDiscoveryCookie,
	serializeProvidersCookie
} from '$lib/constants/discovery';
import { normalizeLocaleTag, normalizeRegionCode } from '$lib/i18n';
import {
	getRegionProviders,
	mergeRegionalProviders
} from '$lib/server/discovery/tmdb-providers';
import { updateUserProvidersInProfile } from '$lib/server/watchlist/user-titles-repo';

interface PreferencesPayload {
	lang?: unknown;
	region?: unknown;
	regionProviders?: unknown;
	discover?: unknown;
	showCommunityTab?: unknown;
}

interface CookieOptions {
	path: string;
	sameSite: 'lax';
	maxAge: number;
	httpOnly: boolean;
	secure: boolean;
}

type PrefResult<T> = { ok: true; value: T } | { ok: false; response: Response };

function applyLangPreference(
	raw: unknown,
	cookies: Cookies,
	cookieOptions: CookieOptions,
	fallback: App.Locals['locale']
): PrefResult<App.Locals['locale']> {
	if (raw === null || raw === '') {
		cookies.delete(LANG_COOKIE_NAME, { path: '/' });
		return { ok: true, value: fallback };
	}
	if (typeof raw !== 'string') {
		return { ok: false, response: json({ error: 'Invalid language value' }, { status: 400 }) };
	}
	const normalized = normalizeLocaleTag(raw);
	if (!normalized) {
		return { ok: false, response: json({ error: 'Unsupported language' }, { status: 400 }) };
	}
	cookies.set(LANG_COOKIE_NAME, normalized, cookieOptions);
	return { ok: true, value: normalized };
}

function applyRegionPreference(
	raw: unknown,
	cookies: Cookies,
	cookieOptions: CookieOptions,
	fallback: string
): PrefResult<string> {
	if (raw === null || raw === '') {
		cookies.delete(REGION_COOKIE_NAME, { path: '/' });
		return { ok: true, value: fallback };
	}
	if (typeof raw !== 'string') {
		return { ok: false, response: json({ error: 'Invalid region value' }, { status: 400 }) };
	}
	const normalized = normalizeRegionCode(raw);
	if (!normalized) {
		return { ok: false, response: json({ error: 'Invalid region code' }, { status: 400 }) };
	}
	cookies.set(REGION_COOKIE_NAME, normalized, cookieOptions);
	return { ok: true, value: normalized };
}

async function syncProvidersToProfile(locals: App.Locals, serialized: string): Promise<void> {
	if (!locals.user || !locals.supabase) return;
	try {
		await updateUserProvidersInProfile(locals.supabase, locals.user.id, serialized);
	} catch {
		// Keep cookie preference even if cloud profile write fails.
	}
}

function extractEnabledProviderIds(raw: unknown): number[] | null {
	if (!raw || typeof raw !== 'object') return null;
	const candidate = (raw as { enabledIds?: unknown }).enabledIds;
	if (!Array.isArray(candidate)) return null;
	return candidate.map((v) => Number(v)).filter((id) => Number.isSafeInteger(id) && id > 0);
}

async function applyRegionProvidersPreference(
	raw: unknown,
	cookies: Cookies,
	cookieOptions: CookieOptions,
	locals: App.Locals,
	nextLocale: App.Locals['locale'],
	nextRegion: string
): Promise<PrefResult<number[]>> {
	if (raw === null) {
		cookies.delete(PROVIDERS_COOKIE_NAME, { path: '/' });
		await syncProvidersToProfile(locals, '');
		return { ok: true, value: [] };
	}

	const enabledInRegionIds = extractEnabledProviderIds(raw);
	if (!enabledInRegionIds) {
		return {
			ok: false,
			response: json({ error: 'Invalid regionProviders payload' }, { status: 400 })
		};
	}

	const regionCatalog = await getRegionProviders(nextLocale, nextRegion);
	const nextProviderIds = mergeRegionalProviders(
		locals.providerIds,
		regionCatalog.map((p) => p.providerId),
		enabledInRegionIds
	);

	const serializedProviders = serializeProvidersCookie(nextProviderIds);
	if (nextProviderIds.length === 0) {
		cookies.delete(PROVIDERS_COOKIE_NAME, { path: '/' });
	} else {
		cookies.set(PROVIDERS_COOKIE_NAME, serializedProviders, cookieOptions);
	}
	await syncProvidersToProfile(locals, serializedProviders);

	return { ok: true, value: nextProviderIds };
}

function applyDiscoverPreference(
	raw: unknown,
	cookies: Cookies,
	cookieOptions: CookieOptions
): PrefResult<App.Locals['discoverPrefs']> {
	if (raw === null) {
		cookies.delete(DISCOVER_COOKIE_NAME, { path: '/' });
		return { ok: true, value: null };
	}

	const sanitized = sanitizeDiscoveryOptions(raw);
	if (!sanitized) {
		return { ok: false, response: json({ error: 'Invalid discover options' }, { status: 400 }) };
	}

	if (isDefaultDiscoveryOptions(sanitized)) {
		cookies.delete(DISCOVER_COOKIE_NAME, { path: '/' });
		return { ok: true, value: null };
	}

	cookies.set(DISCOVER_COOKIE_NAME, serializeDiscoveryCookie(sanitized), cookieOptions);
	return { ok: true, value: sanitized };
}

function applyCommunityPreference(
	raw: unknown,
	cookies: Cookies,
	cookieOptions: CookieOptions
): PrefResult<boolean> {
	if (typeof raw !== 'boolean') {
		return {
			ok: false,
			response: json({ error: 'Invalid showCommunityTab value' }, { status: 400 })
		};
	}

	if (raw) {
		cookies.delete(COMMUNITY_TAB_COOKIE_NAME, { path: '/' });
	} else {
		cookies.set(COMMUNITY_TAB_COOKIE_NAME, '0', cookieOptions);
	}
	return { ok: true, value: raw };
}

export const POST: RequestHandler = async ({ request, cookies, url, locals }) => {
	let payload: PreferencesPayload;
	try {
		payload = (await request.json()) as PreferencesPayload;
	} catch {
		return json({ error: 'Invalid JSON payload' }, { status: 400 });
	}

	const cookieOptions: CookieOptions = {
		path: '/',
		sameSite: 'lax',
		maxAge: PREFERENCE_COOKIE_MAX_AGE_SECONDS,
		httpOnly: false,
		secure: url.protocol === 'https:'
	};

	let nextLocale = locals.locale;
	let nextRegion = locals.region;
	let nextProviderIds = locals.providerIds;
	let nextDiscover = locals.discoverPrefs;
	let nextShowCommunityTab = locals.showCommunityTab;

	if ('lang' in payload) {
		const res = applyLangPreference(payload.lang, cookies, cookieOptions, nextLocale);
		if (!res.ok) return res.response;
		nextLocale = res.value;
		if (locals.user && locals.supabase) {
			try {
				await locals.supabase.auth.updateUser({ data: { locale: nextLocale } });
			} catch {
				// Keep cookie preference even if auth metadata sync fails.
			}
		}
	}

	if ('region' in payload) {
		const res = applyRegionPreference(payload.region, cookies, cookieOptions, nextRegion);
		if (!res.ok) return res.response;
		nextRegion = res.value;
	}

	if ('regionProviders' in payload) {
		const res = await applyRegionProvidersPreference(
			payload.regionProviders,
			cookies,
			cookieOptions,
			locals,
			nextLocale,
			nextRegion
		);
		if (!res.ok) return res.response;
		nextProviderIds = res.value;
	}

	if ('discover' in payload) {
		const res = applyDiscoverPreference(payload.discover, cookies, cookieOptions);
		if (!res.ok) return res.response;
		nextDiscover = res.value;
	}

	if ('showCommunityTab' in payload) {
		const res = applyCommunityPreference(payload.showCommunityTab, cookies, cookieOptions);
		if (!res.ok) return res.response;
		nextShowCommunityTab = res.value;
	}

	return json(
		{
			locale: nextLocale,
			region: nextRegion,
			providerIds: nextProviderIds,
			discover: nextDiscover,
			showCommunityTab: nextShowCommunityTab
		},
		{ headers: { 'cache-control': 'no-store' } }
	);
};
