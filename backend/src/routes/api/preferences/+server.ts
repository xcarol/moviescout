import { json } from '@sveltejs/kit';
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
import type { DiscoveryOptions } from '$lib/types/tmdb';

interface PreferencesPayload {
	lang?: unknown;
	region?: unknown;
	regionProviders?: unknown;
	discover?: unknown;
	showCommunityTab?: unknown;
}

export const POST: RequestHandler = async ({ request, cookies, url, locals }) => {
	let payload: PreferencesPayload;
	try {
		payload = (await request.json()) as PreferencesPayload;
	} catch {
		return json({ error: 'Invalid JSON payload' }, { status: 400 });
	}

	const cookieOptions = {
		path: '/',
		sameSite: 'lax' as const,
		maxAge: PREFERENCE_COOKIE_MAX_AGE_SECONDS,
		httpOnly: false,
		secure: url.protocol === 'https:'
	};

	let nextLocale = locals.locale;
	let nextRegion = locals.region;
	let nextProviderIds = locals.providerIds;
	// eslint-disable-next-line @typescript-eslint/no-redundant-type-constituents -- Codacy resolves $lib types to any
	let nextDiscover: DiscoveryOptions | null = locals.discoverPrefs;
	let nextShowCommunityTab = locals.showCommunityTab;

	if ('lang' in payload) {
		if (payload.lang === null || payload.lang === '') {
			cookies.delete(LANG_COOKIE_NAME, { path: '/' });
		} else if (typeof payload.lang === 'string') {
			const normalized = normalizeLocaleTag(payload.lang);
			if (!normalized) {
				return json({ error: 'Unsupported language' }, { status: 400 });
			}
			cookies.set(LANG_COOKIE_NAME, normalized, cookieOptions);
			nextLocale = normalized;
		} else {
			return json({ error: 'Invalid language value' }, { status: 400 });
		}
	}

	if ('region' in payload) {
		if (payload.region === null || payload.region === '') {
			cookies.delete(REGION_COOKIE_NAME, { path: '/' });
		} else if (typeof payload.region === 'string') {
			const normalized = normalizeRegionCode(payload.region);
			if (!normalized) {
				return json({ error: 'Invalid region code' }, { status: 400 });
			}
			cookies.set(REGION_COOKIE_NAME, normalized, cookieOptions);
			nextRegion = normalized;
		} else {
			return json({ error: 'Invalid region value' }, { status: 400 });
		}
	}

	if ('regionProviders' in payload) {
		if (payload.regionProviders === null) {
			cookies.delete(PROVIDERS_COOKIE_NAME, { path: '/' });
			nextProviderIds = [];
			if (locals.user && locals.supabase) {
				try {
					await updateUserProvidersInProfile(locals.supabase, locals.user.id, '');
				} catch {
					// Keep cookie preference even if cloud profile write fails.
				}
			}
		} else if (
			payload.regionProviders &&
			typeof payload.regionProviders === 'object' &&
			Array.isArray((payload.regionProviders as { enabledIds?: unknown }).enabledIds)
		) {
			const rawEnabled = (payload.regionProviders as { enabledIds: unknown[] }).enabledIds;
			const enabledInRegionIds = rawEnabled
				.map((v) => Number(v))
				.filter((id) => Number.isSafeInteger(id) && id > 0);

			const regionCatalog = await getRegionProviders(nextLocale, nextRegion);
			const regionCatalogIds = regionCatalog.map((p) => p.providerId);

			nextProviderIds = mergeRegionalProviders(
				locals.providerIds,
				regionCatalogIds,
				enabledInRegionIds
			);

			const serializedProviders = serializeProvidersCookie(nextProviderIds);
			if (nextProviderIds.length === 0) {
				cookies.delete(PROVIDERS_COOKIE_NAME, { path: '/' });
			} else {
				cookies.set(PROVIDERS_COOKIE_NAME, serializedProviders, cookieOptions);
			}

			if (locals.user && locals.supabase) {
				try {
					await updateUserProvidersInProfile(
						locals.supabase,
						locals.user.id,
						serializedProviders
					);
				} catch {
					// Keep cookie preference even if cloud profile write fails.
				}
			}
		} else {
			return json({ error: 'Invalid regionProviders payload' }, { status: 400 });
		}
	}

	if ('discover' in payload) {
		if (payload.discover === null) {
			cookies.delete(DISCOVER_COOKIE_NAME, { path: '/' });
			nextDiscover = null;
		} else {
			const sanitized = sanitizeDiscoveryOptions(payload.discover);
			if (!sanitized) {
				return json({ error: 'Invalid discover options' }, { status: 400 });
			}
			if (isDefaultDiscoveryOptions(sanitized)) {
				cookies.delete(DISCOVER_COOKIE_NAME, { path: '/' });
				nextDiscover = null;
			} else {
				cookies.set(
					DISCOVER_COOKIE_NAME,
					serializeDiscoveryCookie(sanitized),
					cookieOptions
				);
				nextDiscover = sanitized;
			}
		}
	}

	if ('showCommunityTab' in payload) {
		if (typeof payload.showCommunityTab !== 'boolean') {
			return json({ error: 'Invalid showCommunityTab value' }, { status: 400 });
		}
		if (payload.showCommunityTab) {
			cookies.delete(COMMUNITY_TAB_COOKIE_NAME, { path: '/' });
		} else {
			cookies.set(COMMUNITY_TAB_COOKIE_NAME, '0', cookieOptions);
		}
		nextShowCommunityTab = payload.showCommunityTab;
	}

	return json(
		{
			locale: nextLocale,
			region: nextRegion,
			providerIds: nextProviderIds,
			discover: nextDiscover,
			showCommunityTab: nextShowCommunityTab
		},
		{
			headers: {
				'cache-control': 'no-store'
			}
		}
	);
};
