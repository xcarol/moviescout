import { TMDB_LIGHT_CACHE_TTL_MS } from '$lib/constants/app';
import type { SupportedLocale } from '$lib/i18n';
import type { MediaType, TitleLightMeta, WatchProviderItem } from '$lib/types/tmdb';
import { TtlLruCache } from '../core/cache';
import { fetchTmdbJson, toTmdbLanguage, type RawRecord } from '../core/tmdb-client';

const lightCache = new TtlLruCache<TitleLightMeta | null>({
	maxEntries: 1500,
	defaultTtlMs: TMDB_LIGHT_CACHE_TTL_MS
});

function extractStreamableProviders(
	rawProviders: RawRecord | undefined,
	region: string
): WatchProviderItem[] {
	const regionData = rawProviders?.results?.[region] as RawRecord | undefined;
	if (!regionData) return [];

	const combined: WatchProviderItem[] = [];
	const seen = new Set<number>();

	for (const group of [regionData.flatrate, regionData.free, regionData.ads]) {
		if (!Array.isArray(group)) continue;
		const sorted = [...group]
			.filter((p): p is RawRecord => Boolean(p && typeof p === 'object' && p.provider_id))
			.sort((a, b) => Number(a.display_priority ?? 999) - Number(b.display_priority ?? 999));

		for (const item of sorted) {
			const providerId = Number(item.provider_id);
			if (!providerId || seen.has(providerId)) continue;
			seen.add(providerId);
			combined.push({
				providerId,
				providerName: String(item.provider_name ?? ''),
				logoPath: item.logo_path ? String(item.logo_path) : null,
				displayPriority: Number(item.display_priority ?? 999)
			});
		}
	}

	return combined;
}

export async function getTitleLightMeta(
	mediaType: MediaType,
	id: number,
	locale: SupportedLocale,
	region: string
): Promise<TitleLightMeta | null> {
	const cleanRegion = region.trim().toUpperCase();
	const tmdbLang = toTmdbLanguage(locale);
	const cacheKey = `light:${mediaType}:${id}:${tmdbLang}:${cleanRegion}`;

	return lightCache.getOrFetch(
		cacheKey,
		async () => {
			const raw = await fetchTmdbJson<RawRecord>(`/${mediaType}/${id}`, {
				append_to_response: 'watch/providers',
				language: tmdbLang
			});
			if (!raw) return null;

			let runtime: number | null = null;
			if (mediaType === 'movie') {
				runtime = typeof raw.runtime === 'number' && raw.runtime > 0 ? raw.runtime : null;
			} else if (Array.isArray(raw.episode_run_time) && raw.episode_run_time.length > 0) {
				const first = Number(raw.episode_run_time[0]);
				runtime = first > 0 ? first : null;
			}

			const providers = extractStreamableProviders(raw['watch/providers'], cleanRegion);
			const genreIds = Array.isArray(raw.genres)
				? raw.genres
						.map((g: unknown) =>
							g && typeof g === 'object' ? Number((g as RawRecord).id ?? 0) : 0
						)
						.filter((gid: number) => Number.isSafeInteger(gid) && gid > 0)
				: [];

			return {
				id: Number(raw.id),
				mediaType,
				title: String(raw.title ?? raw.name ?? ''),
				posterPath: raw.poster_path ? String(raw.poster_path) : null,
				releaseDate: String(raw.release_date ?? raw.first_air_date ?? ''),
				voteAverage: typeof raw.vote_average === 'number' ? raw.vote_average : 0,
				genreIds,
				runtime,
				numberOfSeasons:
					typeof raw.number_of_seasons === 'number' ? raw.number_of_seasons : null,
				numberOfEpisodes:
					typeof raw.number_of_episodes === 'number' ? raw.number_of_episodes : null,
				status: String(raw.status ?? ''),
				type: String(raw.type ?? ''),
				lastAirDate: String(raw.last_air_date ?? ''),
				providers,
				providerIds: providers.map((p) => p.providerId)
			};
		},
		{ shouldCache: (val) => val !== null }
	);
}
