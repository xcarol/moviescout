import { json, type Cookies } from '@sveltejs/kit';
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

type TmdbCookieSession = NonNullable<Awaited<ReturnType<typeof readTmdbSessionCookie>>>;
type ExistingTitleKeys = Awaited<ReturnType<typeof fetchExistingTitleKeysMap>>;
type TmdbFetchStep = 'watchlist' | 'rates' | 'episodes';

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

function parseOptionalRating(value: unknown): number | undefined {
	if (value === undefined || value === null) return undefined;
	const num = Number(value);
	return Number.isFinite(num) ? num : undefined;
}

function parseTrimmedString(value: unknown): string | null {
	if (typeof value !== 'string') return null;
	const trimmed = value.trim();
	return trimmed || null;
}

function toValidIsoDate(value: string | null | undefined): string | undefined {
	if (!value) return undefined;
	const time = new Date(value).getTime();
	return Number.isNaN(time) ? undefined : new Date(time).toISOString();
}

// eslint-disable-next-line @typescript-eslint/no-redundant-type-constituents -- Codacy resolves $lib types to any
function parseTitleItem(entry: unknown): TmdbImportTitlePayload | null {
	if (!entry || typeof entry !== 'object') return null;
	const obj = entry as Record<string, unknown>;
	const tmdbId = parsePositiveId(obj.tmdbId);
	if (!tmdbId || !isMediaType(obj.mediaType)) return null;

	const voteAverage =
		typeof obj.voteAverage === 'number' && Number.isFinite(obj.voteAverage) ? obj.voteAverage : 0;

	return {
		tmdbId,
		mediaType: obj.mediaType,
		name: typeof obj.name === 'string' ? obj.name : '',
		posterPath: typeof obj.posterPath === 'string' ? obj.posterPath : null,
		voteAverage,
		rating: parseOptionalRating(obj.rating),
		ratedDate: parseTrimmedString(obj.ratedDate)
	};
}

function sanitizeTitleItems(raw: unknown): TmdbImportTitlePayload[] {
	if (!Array.isArray(raw)) return [];
	const items: TmdbImportTitlePayload[] = [];
	for (const entry of raw.slice(0, IMPORT_UPLOAD_CHUNK_SIZE)) {
		const parsed = parseTitleItem(entry);
		if (parsed) items.push(parsed);
	}
	return items;
}

// eslint-disable-next-line @typescript-eslint/no-redundant-type-constituents -- Codacy resolves $lib types to any
function parseEpisodeItem(entry: unknown): TmdbImportEpisodePayload | null {
	if (!entry || typeof entry !== 'object') return null;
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
		return null;
	}

	const rawDate = typeof obj.ratedDate === 'string' ? obj.ratedDate : null;
	return {
		episodeTmdbId,
		showTmdbId,
		seasonNumber,
		episodeNumber,
		rating,
		ratedDate: toValidIsoDate(rawDate) ?? new Date().toISOString()
	};
}

function sanitizeEpisodeItems(raw: unknown): TmdbImportEpisodePayload[] {
	if (!Array.isArray(raw)) return [];
	const items: TmdbImportEpisodePayload[] = [];
	for (const entry of raw.slice(0, IMPORT_UPLOAD_CHUNK_SIZE)) {
		const parsed = parseEpisodeItem(entry);
		if (parsed) items.push(parsed);
	}
	return items;
}

function isFetchStep(step: unknown): step is TmdbFetchStep {
	return step === 'watchlist' || step === 'rates' || step === 'episodes';
}

async function fetchStepPayload(
	step: TmdbFetchStep,
	session: TmdbCookieSession,
	locale: App.Locals['locale']
): Promise<{ payload: TmdbImportStepResponse } | { error: string }> {
	try {
		switch (step) {
			case 'watchlist': {
				const items = await fetchTmdbAccountWatchlist(session, locale);
				return { payload: { step, items } };
			}
			case 'rates': {
				const items = await fetchTmdbAccountRates(session, locale);
				return { payload: { step, items } };
			}
			case 'episodes': {
				const items = await fetchTmdbAccountRatedEpisodes(session, locale);
				return { payload: { step, items } };
			}
		}
	} catch {
		const errorLabel =
			step === 'watchlist'
				? 'Failed to fetch TMDB watchlist'
				: step === 'rates'
					? 'Failed to fetch TMDB ratings'
					: 'Failed to fetch TMDB rated episodes';
		return { error: errorLabel };
	}
}

async function handleFetchStep(
	step: TmdbFetchStep,
	session: Awaited<ReturnType<typeof readTmdbSessionCookie>>,
	locale: App.Locals['locale']
): Promise<Response> {
	if (!session) {
		return json({ error: 'TMDB_SESSION_REQUIRED' }, { status: 401, headers: NO_STORE_HEADERS });
	}
	const result = await fetchStepPayload(step, session, locale);
	if ('error' in result) {
		return json({ error: result.error }, { status: 502, headers: NO_STORE_HEADERS });
	}
	return json(result.payload, { headers: NO_STORE_HEADERS });
}

function buildWatchlistRecords(
	watchlistItems: TmdbImportTitlePayload[],
	existing: ExistingTitleKeys,
	ratedKeySet: Set<string>,
	baseTimeMs: number
): { records: BulkUserTitleRecord[]; nextOrderIdx: number } {
	const records: BulkUserTitleRecord[] = [];
	let orderIdx = 0;

	for (const item of watchlistItems) {
		const key = `${item.mediaType}:${item.tmdbId}`;
		if (existing.watchlist.has(key) || existing.rateslist.has(key) || ratedKeySet.has(key)) {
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

	return { records, nextOrderIdx: orderIdx };
}

function toRateRecord(
	item: TmdbImportTitlePayload,
	rating: number,
	prev: ReturnType<ExistingTitleKeys['rateslist']['get']>,
	fallbackCreatedAt: () => string
): BulkUserTitleRecord {
	const validRatedDate = toValidIsoDate(item.ratedDate) ?? (prev?.ratedDate || undefined);
	const createdAt = validRatedDate ?? prev?.createdAt ?? fallbackCreatedAt();

	return {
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
	};
}

function buildRateRecords(
	rateItems: TmdbImportTitlePayload[],
	existing: ExistingTitleKeys,
	baseTimeMs: number,
	startOrderIdx: number
): { records: BulkUserTitleRecord[]; conflicts: { tmdbId: number; mediaType: MediaType }[] } {
	const records: BulkUserTitleRecord[] = [];
	const conflicts: { tmdbId: number; mediaType: MediaType }[] = [];
	let orderIdx = startOrderIdx;

	for (const item of rateItems) {
		const rating = item.rating ?? 0;
		if (!Number.isFinite(rating) || rating <= 0 || rating > 10) continue;

		const key = `${item.mediaType}:${item.tmdbId}`;
		const prev = existing.rateslist.get(key);
		records.push(
			toRateRecord(item, rating, prev, () => new Date(baseTimeMs + orderIdx++).toISOString())
		);
		conflicts.push({ tmdbId: item.tmdbId, mediaType: item.mediaType });
	}

	return { records, conflicts };
}

async function uploadTitles(
	supabase: NonNullable<App.Locals['supabase']>,
	userId: string,
	watchlistItems: TmdbImportTitlePayload[],
	rateItems: TmdbImportTitlePayload[],
	ratedKeySet: Set<string>
): Promise<number> {
	if (watchlistItems.length === 0 && rateItems.length === 0) return 0;

	const existing = await fetchExistingTitleKeysMap(supabase, userId);
	const baseTimeMs = Date.now();
	const watchlist = buildWatchlistRecords(watchlistItems, existing, ratedKeySet, baseTimeMs);
	const rates = buildRateRecords(rateItems, existing, baseTimeMs, watchlist.nextOrderIdx);
	const records = [...watchlist.records, ...rates.records];

	if (records.length > 0) {
		await bulkUpsertImportedUserTitles(supabase, userId, records);
	}
	if (rates.conflicts.length > 0) {
		await deleteWatchlistConflictsForRated(supabase, userId, rates.conflicts);
	}

	return watchlistItems.length + rateItems.length;
}

async function uploadEpisodes(
	supabase: NonNullable<App.Locals['supabase']>,
	userId: string,
	episodeItems: TmdbImportEpisodePayload[]
): Promise<number> {
	if (episodeItems.length === 0) return 0;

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
	await bulkUpsertImportedEpisodeRatings(supabase, userId, episodeRecords);
	return episodeItems.length;
}

async function handleUploadStep(
	body: Record<string, unknown>,
	cookies: Cookies,
	supabase: NonNullable<App.Locals['supabase']>,
	userId: string,
	session: Awaited<ReturnType<typeof readTmdbSessionCookie>>
): Promise<Response> {
	const finalize = body.finalize === true;
	const watchlistItems = sanitizeTitleItems(body.watchlist);
	const rateItems = sanitizeTitleItems(body.rates);
	const episodeItems = sanitizeEpisodeItems(body.episodes);
	const hasPayload = watchlistItems.length > 0 || rateItems.length > 0 || episodeItems.length > 0;

	if (!session && hasPayload) {
		return json({ error: 'TMDB_SESSION_REQUIRED' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	const ratedKeySet = new Set(
		Array.isArray(body.ratedKeys)
			? body.ratedKeys.filter((k): k is string => typeof k === 'string')
			: []
	);

	try {
		const titlesProcessed = await uploadTitles(
			supabase,
			userId,
			watchlistItems,
			rateItems,
			ratedKeySet
		);
		const episodesProcessed = await uploadEpisodes(supabase, userId, episodeItems);
		const processed = titlesProcessed + episodesProcessed;

		if (finalize) {
			clearTmdbSessionCookie(cookies);
			if (session) {
				await revokeTmdbSession(session);
			}
		}

		return json(
			{ step: 'upload', processed, finalized: finalize } satisfies TmdbImportStepResponse,
			{ headers: NO_STORE_HEADERS }
		);
	} catch {
		return json(
			{ error: 'Failed to upload imported data' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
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

	const session = await readTmdbSessionCookie(cookies, locals.user.id);
	if (isFetchStep(body.step)) {
		return handleFetchStep(body.step, session, locals.locale);
	}
	if (body.step === 'upload') {
		return handleUploadStep(body, cookies, locals.supabase, locals.user.id, session);
	}

	return json({ error: 'Invalid import step' }, { status: 400, headers: NO_STORE_HEADERS });
};
