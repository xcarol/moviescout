import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { RATESLIST_NAME, WATCHLIST_NAME } from '$lib/constants/app';
import {
	DEFAULT_DISCOVERY_OPTIONS,
	parseDiscoverySearchParams
} from '$lib/constants/discovery';
import { TmdbConfigError, TmdbUpstreamError } from '$lib/server/core/tmdb-client';
import { getDiscoveryBatch } from '$lib/server/discovery/tmdb-discover';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';
import { fetchUserTitles } from '$lib/server/watchlist/user-titles-repo';
import type { UserTitleEntry } from '$lib/types/user';

function parsePageParam(raw: string | null): number {
	if (!raw) return 1;
	const parsed = Number.parseInt(raw, 10);
	return Number.isSafeInteger(parsed) && parsed > 0 ? Math.min(parsed, 500) : 1;
}

function parseExcludeSet(raw: string | null): Set<string> {
	const set = new Set<string>();
	if (!raw) return set;
	const parts = raw.split(',');
	for (let i = 0; i < parts.length && i < 600; i++) {
		const token = parts[i].trim();
		if (/^(movie|tv)_\d+$/.test(token)) {
			set.add(token);
		}
	}
	return set;
}

export const GET: RequestHandler = async ({ url, locals }) => {
	try {
		const options = parseDiscoverySearchParams(url.searchParams, DEFAULT_DISCOVERY_OPTIONS);
		const moviePage = parsePageParam(url.searchParams.get('moviePage'));
		const tvPage = parsePageParam(url.searchParams.get('tvPage'));
		const excludeKeys = parseExcludeSet(url.searchParams.get('exclude'));

		let activeRegionProviderIds: number[] = [];
		if (options.filterByProviders && locals.providerIds.length > 0) {
			const regionProviders = await getRegionProviders(locals.locale, locals.region);
			activeRegionProviderIds = getActiveRegionProviderIds(
				locals.providerIds,
				regionProviders
			);
		}

		let ratedTitles: UserTitleEntry[] = [];
		if (locals.user && locals.supabase) {
			try {
				const [watchlist, rateslist] = await Promise.all([
					fetchUserTitles(locals.supabase, locals.user.id, WATCHLIST_NAME),
					fetchUserTitles(locals.supabase, locals.user.id, RATESLIST_NAME)
				]);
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
			activeRegionProviderIds,
			moviePage,
			tvPage,
			excludeKeys,
			ratedTitles
		});

		return json(batch, {
			headers: {
				'cache-control': 'private, no-store'
			}
		});
	} catch (err) {
		const status =
			err instanceof TmdbConfigError
				? 503
				: err instanceof TmdbUpstreamError
					? 502
					: 500;
		return json({ error: 'Failed to load discovery batch' }, { status });
	}
};
