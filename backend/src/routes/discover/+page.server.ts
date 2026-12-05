import {
	DEFAULT_DISCOVERY_OPTIONS,
	hasDiscoverySearchParams,
	parseDiscoverySearchParams
} from '$lib/constants/discovery';
import { buildDiscoverSeo } from '$lib/server/discovery/discover-seo';
import { getDiscoveryBatch } from '$lib/server/discovery/tmdb-discover';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ url, locals }) => {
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

	const batch = await getDiscoveryBatch({
		options,
		locale: locals.locale,
		region: locals.region,
		activeRegionProviderIds: enabledProviderIds,
		moviePage: 1,
		tvPage: 1
	});

	return {
		options,
		hasUrlParams,
		enabledProviderIds,
		batch,
		seo: buildDiscoverSeo(locals.locale, options)
	};
};
