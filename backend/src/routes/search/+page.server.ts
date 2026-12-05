import { TmdbConfigError } from '$lib/server/core/tmdb-client';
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
	let items: SearchItem[] = [];
	let loadError = false;

	const searchPromise = query
		? searchAll(query, locals.locale).catch((err) => {
				if (err instanceof TmdbConfigError) throw err;
				loadError = true;
				return [] as SearchItem[];
			})
		: Promise.resolve<SearchItem[]>([]);

	const providersPromise =
		locals.providerIds.length > 0
			? getRegionProviders(locals.locale, locals.region).catch(() => [])
			: Promise.resolve([]);

	const [resolvedItems, regionProviders] = await Promise.all([searchPromise, providersPromise]);
	items = resolvedItems;

	const enabledProviderIds =
		locals.providerIds.length > 0
			? getActiveRegionProviderIds(locals.providerIds, regionProviders)
			: [];

	return {
		query,
		items,
		loadError,
		enabledProviderIds,
		seo: buildSearchSeo(locals.locale, query)
	};
};
