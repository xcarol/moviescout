import { SEEN_RATING } from '$lib/constants/app';
import {
	DISCOVERY_THEME_DEFINITIONS,
	toMovieGenre,
	toTvGenre
} from '$lib/constants/discovery';
import type { SupportedLocale } from '$lib/i18n';
import type { DiscoveryOptions, MediaType, TitleCardItem } from '$lib/types/tmdb';
import type { UserTitleEntry } from '$lib/types/user';
import {
	fetchTmdbJson,
	tmdbCache,
	toTitleSummary,
	toTmdbLanguage,
	type RawRecord
} from '../core/tmdb-client';
import { getTitleLightMeta } from '../titles/tmdb-title-light';

export interface UserGenrePreferences {
	genreWeights: Record<number, number>;
	preferredGenres: number[];
	dislikedGenres: number[];
	hasRatings: boolean;
}

export interface DiscoveryBatchParams {
	options: DiscoveryOptions;
	locale: SupportedLocale;
	region: string;
	activeRegionProviderIds: readonly number[];
	moviePage?: number;
	tvPage?: number;
	excludeKeys?: ReadonlySet<string>;
	ratedTitles?: readonly UserTitleEntry[];
}

export interface DiscoveryBatchResult {
	items: TitleCardItem[];
	nextMoviePage: number;
	nextTvPage: number;
	hasMore: boolean;
}

interface DiscoverPagePayload {
	totalPages: number;
	results: TitleCardItem[];
}

const MAX_TMDB_PAGE = 500;
const TARGET_PER_TYPE = 20;
const MAX_PAGES_PER_BATCH = 2;
const MAX_RATED_SAMPLE_FOR_GENRES = 32;
const LIGHT_CONCURRENCY = 8;

const EMPTY_PREFERENCES: UserGenrePreferences = {
	genreWeights: {},
	preferredGenres: [],
	dislikedGenres: [],
	hasRatings: false
};

function getWeightForRating(rating: number): number {
	if (rating === SEEN_RATING) return 0;
	if (rating >= 9.0) return 1.0;
	if (rating >= 8.0) return 0.7;
	if (rating >= 7.0) return 0.4;
	if (rating >= 6.0) return 0.1;
	if (rating >= 5.0) return -0.3;
	if (rating > 0.0) return -0.8;
	return 0;
}

async function resolveRatedTitlesGenres(
	ratedTitles: readonly UserTitleEntry[],
	locale: SupportedLocale,
	region: string
): Promise<Array<{ mediaType: MediaType; rating: number; genreIds: number[] }>> {
	const numericRated = [...ratedTitles]
		.filter((t) => t.rating > 0 && t.rating !== SEEN_RATING)
		.sort((a, b) => b.ratedDate.localeCompare(a.ratedDate))
		.slice(0, MAX_RATED_SAMPLE_FOR_GENRES);

	if (numericRated.length === 0) return [];

	const enriched: Array<{ mediaType: MediaType; rating: number; genreIds: number[] }> = [];

	for (let i = 0; i < numericRated.length; i += LIGHT_CONCURRENCY) {
		const slice = numericRated.slice(i, i + LIGHT_CONCURRENCY);
		const metas = await Promise.all(
			slice.map((entry) =>
				getTitleLightMeta(entry.mediaType, entry.tmdbId, locale, region).catch(() => null)
			)
		);

		for (let j = 0; j < slice.length; j++) {
			const meta = metas[j];
			if (meta && meta.genreIds.length > 0) {
				enriched.push({
					mediaType: slice[j].mediaType,
					rating: slice[j].rating,
					genreIds: meta.genreIds
				});
			}
		}
	}

	return enriched;
}

function calculatePreferencesForType(
	mediaType: MediaType,
	hasAnyRatings: boolean,
	resolvedRated: ReadonlyArray<{ mediaType: MediaType; rating: number; genreIds: number[] }>
): UserGenrePreferences {
	if (!hasAnyRatings || resolvedRated.length === 0) {
		return hasAnyRatings
			? { ...EMPTY_PREFERENCES, hasRatings: true }
			: EMPTY_PREFERENCES;
	}

	const isMovie = mediaType === 'movie';
	const matching = resolvedRated.filter((t) => t.mediaType === mediaType);
	const source = matching.length > 0 ? matching : resolvedRated;

	const genreWeights = new Map<number, number>();
	const genreCounts = new Map<number, number>();

	for (const item of source) {
		const weight = getWeightForRating(item.rating);
		for (const gid of item.genreIds) {
			const mapped = isMovie ? toMovieGenre(gid) : toTvGenre(gid);
			if (mapped !== null) {
				genreWeights.set(mapped, (genreWeights.get(mapped) ?? 0) + weight);
				genreCounts.set(mapped, (genreCounts.get(mapped) ?? 0) + 1);
			}
		}
	}

	const totalTitles = source.length;
	const normalized: Record<number, number> = {};
	for (const [gid, totalWeight] of genreWeights.entries()) {
		const count = genreCounts.get(gid) ?? 1;
		const avgWeight = totalWeight / count;
		const frequency = count / totalTitles;
		const specificityPenalty = 1.0 / (1.0 + frequency * 1.5);
		normalized[gid] = Math.max(-0.5, Math.min(0.7, avgWeight * specificityPenalty));
	}

	const entries = Object.entries(normalized).map(([k, v]) => [Number(k), v] as const);

	const preferredGenres = entries
		.filter(([, v]) => v > 0.1)
		.sort((a, b) => b[1] - a[1])
		.map(([gid]) => gid);

	const dislikedGenres = entries
		.filter(([, v]) => v < -0.2)
		.sort((a, b) => a[1] - b[1])
		.map(([gid]) => gid);

	return {
		genreWeights: normalized,
		preferredGenres,
		dislikedGenres,
		hasRatings: true
	};
}

function applyRegionAndProviders(
	params: Record<string, string>,
	options: DiscoveryOptions,
	region: string,
	activeRegionProviderIds: readonly number[]
): void {
	const cleanRegion = region.trim().toUpperCase();
	if (cleanRegion) {
		params.watch_region = cleanRegion;
		params.with_watch_monetization_types = 'flatrate|free|ads';
	}

	if (options.filterByProviders && activeRegionProviderIds.length > 0) {
		params.with_watch_providers = activeRegionProviderIds.join('|');
	}
}

function applyThemeOrPersonalGenres(
	params: Record<string, string>,
	options: DiscoveryOptions,
	isMovie: boolean,
	prefs: UserGenrePreferences
): void {
	if (options.theme !== 'any') {
		const def = DISCOVERY_THEME_DEFINITIONS[options.theme];
		const genres = isMovie ? def.movieGenreIds : def.tvGenreIds;
		if (genres.length > 0) {
			params.with_genres = genres.join('|');
		}
		if (def.keywordIds.length > 0) {
			params.with_keywords = def.keywordIds.join('|');
		}
		return;
	}

	if (options.mode === 'forYou') {
		if (prefs.preferredGenres.length > 0) {
			params.with_genres = prefs.preferredGenres.slice(0, 3).join('|');
		}
		if (prefs.dislikedGenres.length > 0) {
			params.without_genres = prefs.dislikedGenres.slice(0, 5).join(',');
		}
	}
}

function applyModeParams(
	params: Record<string, string>,
	mode: DiscoveryOptions['mode'],
	isMovie: boolean,
	hasRatings: boolean
): void {
	switch (mode) {
		case 'forYou':
			params.sort_by = 'popularity.desc';
			params['vote_count.gte'] = hasRatings
				? isMovie
					? '100'
					: '30'
				: isMovie
					? '250'
					: '50';
			params['vote_average.gte'] = hasRatings ? '6.0' : '6.5';
			return;
		case 'hiddenGems':
			params.sort_by = 'vote_average.desc';
			params['vote_count.gte'] = isMovie ? '80' : '25';
			params['vote_count.lte'] = isMovie ? '2500' : '800';
			params['vote_average.gte'] = '7.0';
			return;
		case 'topRated':
			params.sort_by = 'vote_average.desc';
			params['vote_count.gte'] = isMovie ? '1500' : '300';
			params['vote_average.gte'] = '7.5';
			return;
		case 'newReleases': {
			const now = Date.now();
			const datePrefix = isMovie ? 'primary_release_date' : 'first_air_date';
			params.sort_by = `${datePrefix}.desc`;
			params[`${datePrefix}.lte`] = new Date(now).toISOString().slice(0, 10);
			params[`${datePrefix}.gte`] = new Date(now - 365 * 86_400_000).toISOString().slice(0, 10);
			params['vote_count.gte'] = isMovie ? '30' : '15';
			return;
		}
	}
}

const EPOCH_BOUNDS = new Map<DiscoveryOptions['epoch'], { gte?: string; lte?: string }>([
	['e2020s', { gte: '2020-01-01' }],
	['e2010s', { gte: '2010-01-01', lte: '2019-12-31' }],
	['e2000s', { gte: '2000-01-01', lte: '2009-12-31' }],
	['e80s90s', { gte: '1980-01-01', lte: '1999-12-31' }],
	['classics', { lte: '1979-12-31' }]
]);

function applyEpochParams(
	params: Record<string, string>,
	epoch: DiscoveryOptions['epoch'],
	isMovie: boolean
): void {
	const bounds = EPOCH_BOUNDS.get(epoch);
	if (!bounds) return;
	const datePrefix = isMovie ? 'primary_release_date' : 'first_air_date';
	if (bounds.gte) params[`${datePrefix}.gte`] = bounds.gte;
	if (bounds.lte) params[`${datePrefix}.lte`] = bounds.lte;
}

const SHORT_FILM_VOTES = new Map<DiscoveryOptions['mode'], { gte: string; lte?: string }>([
	['topRated', { gte: '100' }],
	['forYou', { gte: '20' }],
	['hiddenGems', { gte: '15', lte: '500' }],
	['newReleases', { gte: '5' }]
]);

function applyMovieDurationParams(params: Record<string, string>, options: DiscoveryOptions): void {
	switch (options.duration) {
		case 'any':
			return;
		case 'shortFilm': {
			params.with_keywords = '263548';
			params['with_runtime.lte'] = '40';
			const voteLimits = SHORT_FILM_VOTES.get(options.mode);
			if (voteLimits) {
				params['vote_count.gte'] = voteLimits.gte;
				if (voteLimits.lte) params['vote_count.lte'] = voteLimits.lte;
			}
			return;
		}
		case 'short':
			params['with_runtime.gte'] = '40';
			params['with_runtime.lte'] = '95';
			return;
		case 'standard':
			params['with_runtime.gte'] = '90';
			params['with_runtime.lte'] = '125';
			return;
		case 'epic':
			params['with_runtime.gte'] = '120';
			return;
	}
}

function buildDiscoverParams(
	options: DiscoveryOptions,
	locale: SupportedLocale,
	region: string,
	activeRegionProviderIds: readonly number[],
	mediaType: MediaType,
	page: number,
	prefs: UserGenrePreferences
): Record<string, string> {
	const isMovie = mediaType === 'movie';
	const params: Record<string, string> = {
		page: String(page),
		language: toTmdbLanguage(locale),
		include_adult: 'false'
	};

	if (!isMovie) {
		params.include_null_first_air_dates = 'false';
	}

	applyRegionAndProviders(params, options, region, activeRegionProviderIds);
	applyThemeOrPersonalGenres(params, options, isMovie, prefs);
	applyModeParams(params, options.mode, isMovie, prefs.hasRatings);
	applyEpochParams(params, options.epoch, isMovie);
	if (isMovie) {
		applyMovieDurationParams(params, options);
	}

	return params;
}

async function fetchDiscoverPage(
	mediaType: MediaType,
	params: Record<string, string>
): Promise<DiscoverPagePayload> {
	const serialized = Object.entries(params)
		.sort(([a], [b]) => a.localeCompare(b))
		.map(([k, v]) => `${k}=${v}`)
		.join('&');
	const cacheKey = `discover:${mediaType}:${serialized}`;

	return tmdbCache.getOrFetch(cacheKey, async () => {
		const raw = await fetchTmdbJson<RawRecord>(`/discover/${mediaType}`, params);
		if (!raw || !Array.isArray(raw.results)) {
			return { totalPages: 0, results: [] };
		}

		const totalPages = Math.min(Number(raw.total_pages ?? 0), MAX_TMDB_PAGE);
		const results: TitleCardItem[] = raw.results
			.filter((item: unknown): item is RawRecord =>
				Boolean(item && typeof item === 'object' && (item as RawRecord).id)
			)
			.map((item: RawRecord) => ({
				...toTitleSummary(item, mediaType),
				popularity: Number(item.popularity ?? 0)
			}));

		return { totalPages, results };
	}) as Promise<DiscoverPagePayload>;
}

async function collectTypeBatch(
	mediaType: MediaType,
	options: DiscoveryOptions,
	locale: SupportedLocale,
	region: string,
	activeRegionProviderIds: readonly number[],
	startPage: number,
	excludeKeys: Set<string>,
	prefs: UserGenrePreferences
): Promise<{ items: TitleCardItem[]; nextPage: number; hasMore: boolean }> {
	if (mediaType === 'tv' && options.duration === 'shortFilm') {
		return { items: [], nextPage: startPage, hasMore: false };
	}

	if (options.filterByProviders && activeRegionProviderIds.length === 0) {
		return { items: [], nextPage: startPage, hasMore: false };
	}

	const collected: TitleCardItem[] = [];
	let currentPage = Math.max(1, startPage);
	let totalPages = currentPage;
	let queried = 0;

	while (
		collected.length < TARGET_PER_TYPE &&
		queried < MAX_PAGES_PER_BATCH &&
		currentPage <= totalPages &&
		currentPage <= MAX_TMDB_PAGE
	) {
		const params = buildDiscoverParams(
			options,
			locale,
			region,
			activeRegionProviderIds,
			mediaType,
			currentPage,
			prefs
		);
		const pageData = await fetchDiscoverPage(mediaType, params);
		totalPages = pageData.totalPages;
		queried++;
		currentPage++;

		if (pageData.results.length === 0) break;

		for (const item of pageData.results) {
			const key = `${item.mediaType}_${item.id}`;
			if (excludeKeys.has(key)) continue;
			excludeKeys.add(key);
			collected.push(item);
			if (collected.length >= TARGET_PER_TYPE) break;
		}
	}

	const hasMore = totalPages > 0 && currentPage <= totalPages && currentPage <= MAX_TMDB_PAGE;
	return { items: collected, nextPage: currentPage, hasMore };
}

function sortDiscoveryItems(
	items: TitleCardItem[],
	mode: DiscoveryOptions['mode'],
	moviePrefs: UserGenrePreferences,
	tvPrefs: UserGenrePreferences
): TitleCardItem[] {
	const copy = [...items];
	if (mode === 'newReleases') {
		return copy.sort((a, b) => b.releaseDate.localeCompare(a.releaseDate));
	}

	if (mode === 'hiddenGems' || mode === 'topRated') {
		return copy.sort((a, b) => {
			if (b.voteAverage !== a.voteAverage) {
				return b.voteAverage - a.voteAverage;
			}
			return (b.popularity ?? 0) - (a.popularity ?? 0);
		});
	}

	const scoreFor = (item: TitleCardItem): number => {
		const weights =
			item.mediaType === 'movie' ? moviePrefs.genreWeights : tvPrefs.genreWeights;
		let boost = 0;
		for (const gid of item.genreIds) {
			boost += weights[gid] ?? 0;
		}
		return item.voteAverage * (1.0 + boost);
	};

	return copy.sort((a, b) => {
		const scoreA = scoreFor(a);
		const scoreB = scoreFor(b);
		if (scoreB !== scoreA) {
			return scoreB - scoreA;
		}
		return (b.popularity ?? 0) - (a.popularity ?? 0);
	});
}

export async function getDiscoveryBatch({
	options,
	locale,
	region,
	activeRegionProviderIds,
	moviePage = 1,
	tvPage = 1,
	excludeKeys,
	ratedTitles = []
}: DiscoveryBatchParams): Promise<DiscoveryBatchResult> {
	const seen = new Set<string>(excludeKeys ?? []);
	const movieSeen = new Set<string>(seen);
	const tvSeen = new Set<string>(seen);

	let moviePrefs = EMPTY_PREFERENCES;
	let tvPrefs = EMPTY_PREFERENCES;

	if (ratedTitles.length > 0 && options.mode === 'forYou') {
		const resolved = await resolveRatedTitlesGenres(ratedTitles, locale, region);
		moviePrefs = calculatePreferencesForType('movie', true, resolved);
		tvPrefs = calculatePreferencesForType('tv', true, resolved);
	}

	const [movieBatch, tvBatch] = await Promise.all([
		collectTypeBatch(
			'movie',
			options,
			locale,
			region,
			activeRegionProviderIds,
			moviePage,
			movieSeen,
			moviePrefs
		),
		collectTypeBatch(
			'tv',
			options,
			locale,
			region,
			activeRegionProviderIds,
			tvPage,
			tvSeen,
			tvPrefs
		)
	]);

	const merged = sortDiscoveryItems(
		[...movieBatch.items, ...tvBatch.items],
		options.mode,
		moviePrefs,
		tvPrefs
	);

	return {
		items: merged,
		nextMoviePage: movieBatch.nextPage,
		nextTvPage: tvBatch.nextPage,
		hasMore: movieBatch.hasMore || tvBatch.hasMore
	};
}
