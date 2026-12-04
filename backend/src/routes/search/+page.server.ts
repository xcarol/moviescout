import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';
import { buildSearchSeo } from '$lib/server/discovery/search-seo';
import { searchAll } from '$lib/server/discovery/tmdb-search';
import type { SearchItem } from '$lib/types/tmdb';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ url, locals }) => {
	const query = url.searchParams.get('q')?.trim() ?? '';

	const [items, regionProviders] = await Promise.all([
		query ? searchAll(query, locals.locale) : Promise.resolve<SearchItem[]>([]),
		locals.providerIds.length > 0
			? getRegionProviders(locals.locale, locals.region)
			: Promise.resolve([])
	]);

	const enabledProviderIds =
		locals.providerIds.length > 0
			? getActiveRegionProviderIds(locals.providerIds, regionProviders)
			: [];

	return {
		query,
		items,
		enabledProviderIds,
		seo: buildSearchSeo(locals.locale, query)
	};
};
