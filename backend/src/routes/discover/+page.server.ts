import {
	DEFAULT_DISCOVERY_OPTIONS,
	hasDiscoverySearchParams,
	parseDiscoverySearchParams
} from '$lib/constants/discovery';
import { RATESLIST_NAME, WATCHLIST_NAME } from '$lib/constants/app';
import { buildDiscoverSeo } from '$lib/server/discovery/discover-seo';
import { getDiscoveryBatch } from '$lib/server/discovery/tmdb-discover';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';
import { fetchUserTitles } from '$lib/server/watchlist/user-titles-repo';
import type { UserTitleEntry } from '$lib/types/user';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ url, locals, parent }) => {
	const hasUrlParams = hasDiscoverySearchParams(url.searchParams);
	const options = hasUrlParams
		? parseDiscoverySearchParams(url.searchParams, DEFAULT_DISCOVERY_OPTIONS)
		: locals.discoverPrefs
			? { ...locals.discoverPrefs }
			: { ...DEFAULT_DISCOVERY_OPTIONS };

	let enabledProviderIds: number[] = [];
	if (locals.providerIds.length > 0) {
		const regionProviders = await getRegionProviders(locals.locale, locals.region);
		enabledProviderIds = getActiveRegionProviderIds(locals.providerIds, regionProviders);
	}

	const excludeKeys = new Set<string>();
	let ratedTitles: UserTitleEntry[] = [];

	if (locals.user && locals.supabase) {
		try {
			const parentData = await parent();
			const watchlist =
				parentData.watchlist ??
				(await fetchUserTitles(locals.supabase, locals.user.id, WATCHLIST_NAME));
			const rateslist =
				parentData.rateslist ??
				(await fetchUserTitles(locals.supabase, locals.user.id, RATESLIST_NAME));

			for (const entry of watchlist) {
				excludeKeys.add(`${entry.mediaType}_${entry.tmdbId}`);
			}
			for (const entry of rateslist) {
				excludeKeys.add(`${entry.mediaType}_${entry.tmdbId}`);
			}
			ratedTitles = rateslist;
		} catch {
			ratedTitles = [];
		}
	}

	const batch = await getDiscoveryBatch({
		options,
		locale: locals.locale,
		region: locals.region,
		activeRegionProviderIds: enabledProviderIds,
		moviePage: 1,
		tvPage: 1,
		excludeKeys,
		ratedTitles
	});

	return {
		options,
		hasUrlParams,
		enabledProviderIds,
		batch,
		seo: buildDiscoverSeo(locals.locale, options)
	};
};
