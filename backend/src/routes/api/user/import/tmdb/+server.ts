import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { IMPORT_UPLOAD_CHUNK_SIZE, RATESLIST_NAME, WATCHLIST_NAME } from '$lib/constants/app';
import {
	fetchTmdbAccountRatedEpisodes,
	fetchTmdbAccountRates,
	fetchTmdbAccountWatchlist
} from '$lib/server/import/tmdb-import';
import {
	clearTmdbSessionCookie,
	readTmdbSessionCookie,
	revokeTmdbSession
} from '$lib/server/import/tmdb-oauth';
import {
	bulkUpsertImportedEpisodeRatings,
	bulkUpsertImportedUserTitles,
	deleteWatchlistConflictsForRated,
	fetchExistingTitleKeysMap,
	type BulkEpisodeRatingRecord,
	type BulkUserTitleRecord
} from '$lib/server/watchlist/user-titles-repo';
import type {
	TmdbImportEpisodePayload,
	TmdbImportStepResponse,
	TmdbImportTitlePayload
} from '$lib/types/import';
import type { MediaType } from '$lib/types/tmdb';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

function isMediaType(value: unknown): value is MediaType {
	return value === 'movie' || value === 'tv';
}

function parsePositiveId(value: unknown): number | null {
	const num = Number(value);
	return Number.isSafeInteger(num) && num > 0 ? num : null;
}

function parseNonNegativeInt(value: unknown): number | null {
	const num = Number(value);
	return Number.isSafeInteger(num) && num >= 0 ? num : null;
}

function sanitizeTitleItems(raw: unknown): TmdbImportTitlePayload[] {
	if (!Array.isArray(raw)) return [];
	const items: TmdbImportTitlePayload[] = [];
	for (const entry of raw.slice(0, IMPORT_UPLOAD_CHUNK_SIZE)) {
		if (!entry || typeof entry !== 'object') continue;
		const obj = entry as Record<string, unknown>;
		const tmdbId = parsePositiveId(obj.tmdbId);
		if (!tmdbId || !isMediaType(obj.mediaType)) continue;
		const rating =
			obj.rating === undefined || obj.rating === null ? undefined : Number(obj.rating);
		const ratedDate =
			typeof obj.ratedDate === 'string' && obj.ratedDate.trim() ? obj.ratedDate.trim() : null;
		items.push({
			tmdbId,
			mediaType: obj.mediaType,
			name: typeof obj.name === 'string' ? obj.name : '',
			posterPath: typeof obj.posterPath === 'string' ? obj.posterPath : null,
			voteAverage: typeof obj.voteAverage === 'number' && Number.isFinite(obj.voteAverage)
				? obj.voteAverage
				: 0,
			rating: rating !== undefined && Number.isFinite(rating) ? rating : undefined,
			ratedDate
		});
	}
	return items;
}

function sanitizeEpisodeItems(raw: unknown): TmdbImportEpisodePayload[] {
	if (!Array.isArray(raw)) return [];
	const items: TmdbImportEpisodePayload[] = [];
	for (const entry of raw.slice(0, IMPORT_UPLOAD_CHUNK_SIZE)) {
		if (!entry || typeof entry !== 'object') continue;
		const obj = entry as Record<string, unknown>;
		const episodeTmdbId = parsePositiveId(obj.episodeTmdbId);
		const showTmdbId = parsePositiveId(obj.showTmdbId);
		const seasonNumber = parseNonNegativeInt(obj.seasonNumber);
		const episodeNumber = parsePositiveId(obj.episodeNumber);
		const rating = Number(obj.rating);
		if (
			!episodeTmdbId ||
			!showTmdbId ||
			seasonNumber === null ||
			!episodeNumber ||
			!Number.isFinite(rating) ||
			rating <= 0 ||
			rating > 10
		) {
			continue;
		}
		const ratedDate =
			typeof obj.ratedDate === 'string' && !Number.isNaN(new Date(obj.ratedDate).getTime())
				? new Date(obj.ratedDate).toISOString()
				: new Date().toISOString();
		items.push({
			episodeTmdbId,
			showTmdbId,
			seasonNumber,
			episodeNumber,
			rating,
			ratedDate
		});
	}
	return items;
}

export const POST: RequestHandler = async ({ request, cookies, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const step = body.step;
	const session = await readTmdbSessionCookie(cookies, locals.user.id);

	if (step === 'watchlist') {
		if (!session) {
			return json(
				{ error: 'TMDB_SESSION_REQUIRED' },
				{ status: 401, headers: NO_STORE_HEADERS }
			);
		}
		try {
			const items = await fetchTmdbAccountWatchlist(session, locals.locale);
			return json(
				{ step: 'watchlist', items } satisfies TmdbImportStepResponse,
				{ headers: NO_STORE_HEADERS }
			);
		} catch {
			return json(
				{ error: 'Failed to fetch TMDB watchlist' },
				{ status: 502, headers: NO_STORE_HEADERS }
			);
		}
	}

	if (step === 'rates') {
		if (!session) {
			return json(
				{ error: 'TMDB_SESSION_REQUIRED' },
				{ status: 401, headers: NO_STORE_HEADERS }
			);
		}
		try {
			const items = await fetchTmdbAccountRates(session, locals.locale);
			return json(
				{ step: 'rates', items } satisfies TmdbImportStepResponse,
				{ headers: NO_STORE_HEADERS }
			);
		} catch {
			return json(
				{ error: 'Failed to fetch TMDB ratings' },
				{ status: 502, headers: NO_STORE_HEADERS }
			);
		}
	}

	if (step === 'episodes') {
		if (!session) {
			return json(
				{ error: 'TMDB_SESSION_REQUIRED' },
				{ status: 401, headers: NO_STORE_HEADERS }
			);
		}
		try {
			const items = await fetchTmdbAccountRatedEpisodes(session, locals.locale);
			return json(
				{ step: 'episodes', items } satisfies TmdbImportStepResponse,
				{ headers: NO_STORE_HEADERS }
			);
		} catch {
			return json(
				{ error: 'Failed to fetch TMDB rated episodes' },
				{ status: 502, headers: NO_STORE_HEADERS }
			);
		}
	}

	if (step === 'upload') {
		const finalize = body.finalize === true;
		const watchlistItems = sanitizeTitleItems(body.watchlist);
		const rateItems = sanitizeTitleItems(body.rates);
		const episodeItems = sanitizeEpisodeItems(body.episodes);
		const ratedKeySet = new Set(
			Array.isArray(body.ratedKeys)
				? body.ratedKeys.filter((k): k is string => typeof k === 'string')
				: []
		);

		if (!session && (watchlistItems.length > 0 || rateItems.length > 0 || episodeItems.length > 0)) {
			return json(
				{ error: 'TMDB_SESSION_REQUIRED' },
				{ status: 401, headers: NO_STORE_HEADERS }
			);
		}

		try {
			let processed = 0;
			if (watchlistItems.length > 0 || rateItems.length > 0) {
				const existing = await fetchExistingTitleKeysMap(locals.supabase, locals.user.id);
				const baseTimeMs = Date.now();
				const records: BulkUserTitleRecord[] = [];
				const ratedConflicts: Array<{ tmdbId: number; mediaType: MediaType }> = [];

				let orderIdx = 0;
				for (const item of watchlistItems) {
					const key = `${item.mediaType}:${item.tmdbId}`;
					if (
						existing.watchlist.has(key) ||
						existing.rateslist.has(key) ||
						ratedKeySet.has(key)
					) {
						continue;
					}
					records.push({
						tmdbId: item.tmdbId,
						mediaType: item.mediaType,
						listName: WATCHLIST_NAME,
						rating: 0,
						isPinned: false,
						notifyNewSeasons: false,
						lastNotifiedSeason: 0,
						name: item.name,
						posterPath: item.posterPath,
						voteAverage: item.voteAverage,
						createdAt: new Date(baseTimeMs + orderIdx++).toISOString()
					});
				}

				for (const item of rateItems) {
					const rating = item.rating ?? 0;
					if (!Number.isFinite(rating) || rating <= 0 || rating > 10) continue;

					const key = `${item.mediaType}:${item.tmdbId}`;
					const prev = existing.rateslist.get(key);
					const validRatedDate =
						item.ratedDate && !Number.isNaN(new Date(item.ratedDate).getTime())
							? new Date(item.ratedDate).toISOString()
							: prev?.ratedDate || undefined;
					const createdAt = validRatedDate ?? prev?.createdAt ?? new Date(baseTimeMs + orderIdx++).toISOString();

					records.push({
						tmdbId: item.tmdbId,
						mediaType: item.mediaType,
						listName: RATESLIST_NAME,
						rating,
						isPinned: prev?.isPinned ?? false,
						notifyNewSeasons: prev?.notifyNewSeasons ?? false,
						lastNotifiedSeason: prev?.lastNotifiedSeason ?? 0,
						name: item.name,
						posterPath: item.posterPath,
						voteAverage: item.voteAverage,
						createdAt,
						ratedDate: validRatedDate
					});
					ratedConflicts.push({ tmdbId: item.tmdbId, mediaType: item.mediaType });
				}

				if (records.length > 0) {
					await bulkUpsertImportedUserTitles(locals.supabase, locals.user.id, records);
				}
				if (ratedConflicts.length > 0) {
					await deleteWatchlistConflictsForRated(locals.supabase, locals.user.id, ratedConflicts);
				}
				processed += watchlistItems.length + rateItems.length;
			}

			if (episodeItems.length > 0) {
				const baseTimeMs = Date.now();
				const episodeRecords: BulkEpisodeRatingRecord[] = episodeItems.map((ep, idx) => ({
					episodeTmdbId: ep.episodeTmdbId,
					showTmdbId: ep.showTmdbId,
					seasonNumber: ep.seasonNumber,
					episodeNumber: ep.episodeNumber,
					rating: ep.rating,
					ratedDate: ep.ratedDate,
					createdAt: new Date(baseTimeMs + idx).toISOString()
				}));
				await bulkUpsertImportedEpisodeRatings(locals.supabase, locals.user.id, episodeRecords);
				processed += episodeItems.length;
			}

			let finalized = false;
			if (finalize) {
				clearTmdbSessionCookie(cookies);
				if (session) {
					await revokeTmdbSession(session);
				}
				finalized = true;
			}

			return json(
				{ step: 'upload', processed, finalized } satisfies TmdbImportStepResponse,
				{ headers: NO_STORE_HEADERS }
			);
		} catch {
			return json(
				{ error: 'Failed to upload imported data' },
				{ status: 500, headers: NO_STORE_HEADERS }
			);
		}
	}

	return json({ error: 'Invalid import step' }, { status: 400, headers: NO_STORE_HEADERS });
};
