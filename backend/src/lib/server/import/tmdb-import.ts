import { env } from '$env/dynamic/private';
import { TMDB_TIMEOUT_MS } from '$lib/constants/app';
import { TMDB_API_BASE_URL, TMDB_API_V4_BASE_URL } from '$lib/constants/urls';
import type { SupportedLocale } from '$lib/i18n';
import {
	TmdbConfigError,
	TmdbUpstreamError,
	toTmdbLanguage,
	type RawRecord
} from '$lib/server/core/tmdb-client';
import type {
	TmdbImportEpisodePayload,
	TmdbImportTitlePayload
} from '$lib/types/import';
import type { MediaType } from '$lib/types/tmdb';
import type { TmdbSessionData } from './tmdb-oauth';

const MAX_PAGES = 500;

function getTmdbReadToken(): string {
	const token = env.TMDB_API_RAT?.trim();
	if (!token) {
		throw new TmdbConfigError();
	}
	return token;
}

async function fetchPagedTmdb(options: {
	baseUrl: string;
	path: string;
	params?: Record<string, string>;
	bearerToken: string;
}): Promise<RawRecord[]> {
	const results: RawRecord[] = [];
	let page = 1;
	let totalPages = 1;

	while (page <= totalPages && page <= MAX_PAGES) {
		const url = new URL(`${options.baseUrl}${options.path}`);
		for (const [key, value] of Object.entries(options.params ?? {})) {
			if (value) url.searchParams.set(key, value);
		}
		url.searchParams.set('page', String(page));

		const response = await fetch(url, {
			headers: {
				Authorization: `Bearer ${options.bearerToken}`,
				Accept: 'application/json'
			},
			signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
		});

		if (!response.ok) {
			throw new TmdbUpstreamError(response.status, options.path);
		}

		const data = (await response.json()) as RawRecord;
		totalPages = Math.max(1, Number(data.total_pages ?? 1) || 1);
		const pageItems = Array.isArray(data.results) ? (data.results as RawRecord[]) : [];
		for (const item of pageItems) {
			if (item && typeof item === 'object') {
				results.push(item);
			}
		}

		page++;
	}

	return results;
}

function mapTitlePayload(raw: RawRecord, mediaType: MediaType): TmdbImportTitlePayload | null {
	const tmdbId = Number(raw.id ?? 0);
	if (!Number.isSafeInteger(tmdbId) || tmdbId <= 0) return null;

	return {
		tmdbId,
		mediaType,
		name: String(raw.title ?? raw.name ?? ''),
		posterPath: typeof raw.poster_path === 'string' && raw.poster_path ? raw.poster_path : null,
		voteAverage: Number(raw.vote_average ?? 0) || 0
	};
}

function extractV4Rating(raw: RawRecord): { rating: number; ratedDate: string | null } {
	let rating = 0;
	let ratedDate: string | null = null;

	const accountRating = raw.account_rating;
	if (accountRating && typeof accountRating === 'object') {
		rating = Number((accountRating as RawRecord).value ?? 0) || 0;
		const createdAt = (accountRating as RawRecord).created_at;
		if (typeof createdAt === 'string' && createdAt.trim()) {
			const parsed = new Date(createdAt.trim());
			if (!Number.isNaN(parsed.getTime()) && parsed.getUTCFullYear() >= 2000) {
				ratedDate = parsed.toISOString();
			}
		}
	} else if (typeof accountRating === 'number') {
		rating = accountRating;
	} else if (raw.rating != null) {
		rating = Number(raw.rating) || 0;
	}

	if (!Number.isFinite(rating)) rating = 0;
	return { rating, ratedDate };
}

export async function fetchTmdbAccountWatchlist(
	session: TmdbSessionData,
	locale: SupportedLocale
): Promise<TmdbImportTitlePayload[]> {
	const bearerToken = getTmdbReadToken();
	const language = toTmdbLanguage(locale);
	const params = {
		session_id: session.sessionId,
		language
	};

	const [moviesRaw, tvRaw] = await Promise.all([
		fetchPagedTmdb({
			baseUrl: TMDB_API_BASE_URL,
			path: `/account/${session.v3Id}/watchlist/movies`,
			params,
			bearerToken
		}),
		fetchPagedTmdb({
			baseUrl: TMDB_API_BASE_URL,
			path: `/account/${session.v3Id}/watchlist/tv`,
			params,
			bearerToken
		})
	]);

	const items: TmdbImportTitlePayload[] = [];
	for (const raw of moviesRaw) {
		const mapped = mapTitlePayload(raw, 'movie');
		if (mapped) items.push(mapped);
	}
	for (const raw of tvRaw) {
		const mapped = mapTitlePayload(raw, 'tv');
		if (mapped) items.push(mapped);
	}
	return items;
}

export async function fetchTmdbAccountRates(
	session: TmdbSessionData,
	locale: SupportedLocale
): Promise<TmdbImportTitlePayload[]> {
	const language = toTmdbLanguage(locale);
	const params = { language };

	const [moviesRaw, tvRaw] = await Promise.all([
		fetchPagedTmdb({
			baseUrl: TMDB_API_V4_BASE_URL,
			path: `/account/${encodeURIComponent(session.v4AccountId)}/movie/rated`,
			params,
			bearerToken: session.accessToken
		}),
		fetchPagedTmdb({
			baseUrl: TMDB_API_V4_BASE_URL,
			path: `/account/${encodeURIComponent(session.v4AccountId)}/tv/rated`,
			params,
			bearerToken: session.accessToken
		})
	]);

	const items: TmdbImportTitlePayload[] = [];
	for (const raw of moviesRaw) {
		const base = mapTitlePayload(raw, 'movie');
		if (!base) continue;
		const { rating, ratedDate } = extractV4Rating(raw);
		if (rating <= 0) continue;
		items.push({ ...base, rating, ratedDate });
	}
	for (const raw of tvRaw) {
		const base = mapTitlePayload(raw, 'tv');
		if (!base) continue;
		const { rating, ratedDate } = extractV4Rating(raw);
		if (rating <= 0) continue;
		items.push({ ...base, rating, ratedDate });
	}
	return items;
}

export async function fetchTmdbAccountRatedEpisodes(
	session: TmdbSessionData,
	locale: SupportedLocale
): Promise<TmdbImportEpisodePayload[]> {
	const bearerToken = getTmdbReadToken();
	const language = toTmdbLanguage(locale);

	const rawEpisodes = await fetchPagedTmdb({
		baseUrl: TMDB_API_BASE_URL,
		path: `/account/${session.v3Id}/rated/tv/episodes`,
		params: {
			session_id: session.sessionId,
			language
		},
		bearerToken
	});

	const nowIso = new Date().toISOString();
	const episodes: TmdbImportEpisodePayload[] = [];
	for (const raw of rawEpisodes) {
		const episodeTmdbId = Number(raw.id ?? 0);
		const showTmdbId = Number(raw.show_id ?? 0);
		const seasonNumber = Number(raw.season_number ?? -1);
		const episodeNumber = Number(raw.episode_number ?? 0);
		const rating = Number(raw.rating ?? 0);
		if (
			!Number.isSafeInteger(episodeTmdbId) ||
			episodeTmdbId <= 0 ||
			!Number.isSafeInteger(showTmdbId) ||
			showTmdbId <= 0 ||
			!Number.isSafeInteger(seasonNumber) ||
			seasonNumber < 0 ||
			!Number.isSafeInteger(episodeNumber) ||
			episodeNumber <= 0 ||
			!Number.isFinite(rating) ||
			rating <= 0
		) {
			continue;
		}

		episodes.push({
			episodeTmdbId,
			showTmdbId,
			seasonNumber,
			episodeNumber,
			rating,
			ratedDate: nowIso
		});
	}

	return episodes;
}
