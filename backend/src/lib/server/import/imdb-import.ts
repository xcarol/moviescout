import type { SupportedLocale } from '$lib/i18n';
import {
	fetchTmdbJson,
	tmdbCache,
	toTmdbLanguage,
	type RawRecord
} from '$lib/server/core/tmdb-client';
import {
	hasUserTitleInLists,
	upsertRateTitle,
	upsertWatchlistTitle
} from '$lib/server/watchlist/user-titles-repo';
import type { ImdbImportMode } from '$lib/types/import';
import type { MediaType } from '$lib/types/tmdb';
import { normalizeImdbRatedDate } from '$lib/utils/imdb-csv';
import type { SupabaseClient } from '@supabase/supabase-js';

const IMDB_ID_RE = /^tt\d+$/i;

export interface ResolvedImdbTitle {
	id: number;
	mediaType: MediaType;
	title: string;
	posterPath: string | null;
	voteAverage: number;
}

export interface ImdbImportEntryInput {
	imdbId: string;
	mode: ImdbImportMode;
	rating?: number | null;
	ratedDate?: string | null;
}

function mapRawFindResult(raw: RawRecord, mediaType: MediaType): ResolvedImdbTitle | null {
	const id = Number(raw.id ?? 0);
	if (!Number.isSafeInteger(id) || id <= 0) return null;
	return {
		id,
		mediaType,
		title: String(raw.title ?? raw.name ?? ''),
		posterPath: typeof raw.poster_path === 'string' && raw.poster_path ? raw.poster_path : null,
		voteAverage: Number(raw.vote_average ?? 0) || 0
	};
}

export async function findTmdbTitleByImdbId(
	imdbId: string,
	locale: SupportedLocale
): Promise<ResolvedImdbTitle | null> {
	const normalizedId = imdbId.trim();
	if (!IMDB_ID_RE.test(normalizedId)) return null;

	const tmdbLang = toTmdbLanguage(locale);
	const cacheKey = `find:imdb:${normalizedId.toLowerCase()}:${tmdbLang}`;

	return (await tmdbCache.getOrFetch(cacheKey, async () => {
		const data = await fetchTmdbJson<RawRecord>(`/find/${encodeURIComponent(normalizedId)}`, {
			external_source: 'imdb_id',
			language: tmdbLang
		});
		if (!data) return null;

		const movieResults = Array.isArray(data.movie_results) ? (data.movie_results as RawRecord[]) : [];
		if (movieResults.length > 0) {
			const mapped = mapRawFindResult(movieResults[0], 'movie');
			if (mapped) return mapped;
		}

		const tvResults = Array.isArray(data.tv_results) ? (data.tv_results as RawRecord[]) : [];
		if (tvResults.length > 0) {
			const mapped = mapRawFindResult(tvResults[0], 'tv');
			if (mapped) return mapped;
		}

		return null;
	})) as ResolvedImdbTitle | null;
}

export async function importSingleImdbEntry(
	supabase: SupabaseClient,
	userId: string,
	entry: ImdbImportEntryInput,
	locale: SupportedLocale
): Promise<'success' | 'failed'> {
	const normalizedId = entry.imdbId.trim();
	if (!IMDB_ID_RE.test(normalizedId)) {
		return 'failed';
	}

	const title = await findTmdbTitleByImdbId(normalizedId, locale);
	if (!title) {
		return 'failed';
	}

	const { inWatchlist, inRateslist } = await hasUserTitleInLists(
		supabase,
		userId,
		title.id,
		title.mediaType
	);

	if (entry.mode === 'watchlist') {
		if (inWatchlist || inRateslist) {
			return 'success';
		}

		await upsertWatchlistTitle(supabase, userId, {
			tmdbId: title.id,
			mediaType: title.mediaType,
			name: title.title,
			posterPath: title.posterPath,
			voteAverage: title.voteAverage
		});
		return 'success';
	}

	if (inRateslist) {
		return 'success';
	}

	const rating = Number(entry.rating);
	if (!Number.isFinite(rating) || rating < 1 || rating > 10) {
		return 'failed';
	}

	const ratedDate = normalizeImdbRatedDate(entry.ratedDate ?? undefined) ?? undefined;
	await upsertRateTitle(supabase, userId, {
		tmdbId: title.id,
		mediaType: title.mediaType,
		rating,
		name: title.title,
		posterPath: title.posterPath,
		voteAverage: title.voteAverage,
		ratedDate
	});
	return 'success';
}
