import { MAX_PINNED_TITLES, RATESLIST_NAME, WATCHLIST_NAME } from '$lib/constants/app';
import type { MediaType } from '$lib/types/tmdb';
import type { UserEpisodeRating, UserTitleEntry } from '$lib/types/user';
import type { SupabaseClient } from '@supabase/supabase-js';

export class PinLimitReachedError extends Error {
	constructor() {
		super('PIN_LIMIT_REACHED');
		this.name = 'PinLimitReachedError';
	}
}

const USER_TITLES_SELECT =
	'tmdb_id, media_type, rating, is_pinned, notify_new_seasons, last_notified_season, created_at, rated_date, name, poster_path, vote_average';

const PAGE_LIMIT = 1000;

function normalizePosterSuffix(raw: unknown): string | null {
	if (typeof raw !== 'string') return null;
	const trimmed = raw.trim();
	if (!trimmed) return null;
	const marker = '/t/p/';
	const idx = trimmed.indexOf(marker);
	if (idx !== -1) {
		const rest = trimmed.slice(idx + marker.length);
		const slashIdx = rest.indexOf('/');
		return slashIdx !== -1 ? rest.slice(slashIdx) : trimmed;
	}
	return trimmed;
}

function mapRowToUserTitle(row: Record<string, unknown>): UserTitleEntry | null {
	const tmdbId = Number(row.tmdb_id ?? 0);
	const rawType = String(row.media_type ?? '');
	if (!Number.isSafeInteger(tmdbId) || tmdbId <= 0 || (rawType !== 'movie' && rawType !== 'tv')) {
		return null;
	}

	return {
		tmdbId,
		mediaType: rawType as MediaType,
		name: String(row.name ?? ''),
		posterPath: normalizePosterSuffix(row.poster_path),
		voteAverage: typeof row.vote_average === 'number' ? row.vote_average : Number(row.vote_average ?? 0) || 0,
		rating: typeof row.rating === 'number' ? row.rating : Number(row.rating ?? 0) || 0,
		isPinned: Boolean(row.is_pinned),
		notifyNewSeasons: Boolean(row.notify_new_seasons),
		lastNotifiedSeason:
			typeof row.last_notified_season === 'number'
				? Math.max(0, row.last_notified_season)
				: 0,
		createdAt: row.created_at ? String(row.created_at) : '',
		ratedDate: row.rated_date ? String(row.rated_date) : ''
	};
}

export async function fetchUserTitles(
	supabase: SupabaseClient,
	userId: string,
	listName: typeof WATCHLIST_NAME | typeof RATESLIST_NAME
): Promise<UserTitleEntry[]> {
	const results: UserTitleEntry[] = [];
	let start = 0;

	while (true) {
		const { data, error } = await supabase
			.from('user_titles')
			.select(USER_TITLES_SELECT)
			.eq('user_id', userId)
			.eq('list_name', listName)
			.order('created_at', { ascending: true })
			.range(start, start + PAGE_LIMIT - 1);

		if (error) {
			throw error;
		}
		if (!Array.isArray(data) || data.length === 0) {
			break;
		}

		for (const raw of data) {
			if (raw && typeof raw === 'object') {
				const mapped = mapRowToUserTitle(raw as Record<string, unknown>);
				if (mapped) results.push(mapped);
			}
		}

		if (data.length < PAGE_LIMIT) {
			break;
		}
		start += PAGE_LIMIT;
	}

	return results;
}

export async function fetchEpisodeRatings(
	supabase: SupabaseClient,
	userId: string
): Promise<UserEpisodeRating[]> {
	const { data, error } = await supabase
		.from('user_episode_ratings')
		.select(
			'episode_tmdb_id, show_tmdb_id, season_number, episode_number, rating, rated_date, created_at'
		)
		.eq('user_id', userId)
		.order('rated_date', { ascending: false })
		.limit(5000);

	if (error) {
		throw error;
	}
	if (!Array.isArray(data)) return [];

	const items: UserEpisodeRating[] = [];
	for (const raw of data) {
		if (!raw || typeof raw !== 'object') continue;
		const row = raw as Record<string, unknown>;
		const episodeTmdbId = Number(row.episode_tmdb_id ?? 0);
		const showTmdbId = Number(row.show_tmdb_id ?? 0);
		const seasonNumber = Number(row.season_number ?? 0);
		const episodeNumber = Number(row.episode_number ?? 0);
		const rating = Number(row.rating ?? 0);
		if (!episodeTmdbId || !showTmdbId || rating <= 0) continue;

		items.push({
			episodeTmdbId,
			showTmdbId,
			seasonNumber,
			episodeNumber,
			rating,
			ratedDate: String(row.rated_date ?? row.created_at ?? '')
		});
	}

	return items;
}

export async function fetchAllUserLists(
	supabase: SupabaseClient,
	userId: string
): Promise<{
	watchlist: UserTitleEntry[];
	rateslist: UserTitleEntry[];
	episodeRatings: UserEpisodeRating[];
}> {
	const [watchlist, rateslist, episodeRatings] = await Promise.all([
		fetchUserTitles(supabase, userId, WATCHLIST_NAME),
		fetchUserTitles(supabase, userId, RATESLIST_NAME),
		fetchEpisodeRatings(supabase, userId)
	]);

	return { watchlist, rateslist, episodeRatings };
}

export interface UpsertWatchlistInput {
	tmdbId: number;
	mediaType: MediaType;
	name: string;
	posterPath?: string | null;
	voteAverage?: number;
	lastNotifiedSeason?: number;
}

export async function upsertWatchlistTitle(
	supabase: SupabaseClient,
	userId: string,
	input: UpsertWatchlistInput
): Promise<void> {
	const { error } = await supabase.from('user_titles').upsert(
		{
			user_id: userId,
			tmdb_id: input.tmdbId,
			media_type: input.mediaType,
			list_name: WATCHLIST_NAME,
			is_pinned: false,
			name: input.name,
			poster_path: normalizePosterSuffix(input.posterPath),
			vote_average: input.voteAverage ?? 0,
			last_notified_season: Math.max(0, input.lastNotifiedSeason ?? 0)
		},
		{ onConflict: 'user_id, tmdb_id, media_type, list_name' }
	);

	if (error) throw error;
}

export async function deleteWatchlistTitle(
	supabase: SupabaseClient,
	userId: string,
	tmdbId: number,
	mediaType: MediaType
): Promise<void> {
	const { error } = await supabase
		.from('user_titles')
		.delete()
		.eq('user_id', userId)
		.eq('tmdb_id', tmdbId)
		.eq('media_type', mediaType)
		.eq('list_name', WATCHLIST_NAME);

	if (error) throw error;
}

export async function updatePinned(
	supabase: SupabaseClient,
	userId: string,
	tmdbId: number,
	mediaType: MediaType,
	isPinned: boolean
): Promise<void> {
	if (isPinned) {
		const { data: pinnedRows, error: countError } = await supabase
			.from('user_titles')
			.select('tmdb_id, media_type')
			.eq('user_id', userId)
			.eq('list_name', WATCHLIST_NAME)
			.eq('is_pinned', true);

		if (countError) throw countError;

		const otherPinnedCount = (pinnedRows ?? []).filter((row) => {
			const r = row as Record<string, unknown>;
			return !(Number(r.tmdb_id) === tmdbId && String(r.media_type) === mediaType);
		}).length;

		if (otherPinnedCount >= MAX_PINNED_TITLES) {
			throw new PinLimitReachedError();
		}
	}

	const { error } = await supabase
		.from('user_titles')
		.update({ is_pinned: isPinned })
		.eq('user_id', userId)
		.eq('tmdb_id', tmdbId)
		.eq('media_type', mediaType)
		.eq('list_name', WATCHLIST_NAME);

	if (error) throw error;
}

export interface UpsertRateInput {
	tmdbId: number;
	mediaType: MediaType;
	rating: number;
	name: string;
	posterPath?: string | null;
	voteAverage?: number;
	notifyNewSeasons?: boolean;
	ratedDate?: string;
}

export async function upsertRateTitle(
	supabase: SupabaseClient,
	userId: string,
	input: UpsertRateInput
): Promise<string> {
	const ratedDate = input.ratedDate || new Date().toISOString();
	const { error } = await supabase.from('user_titles').upsert(
		{
			user_id: userId,
			tmdb_id: input.tmdbId,
			media_type: input.mediaType,
			list_name: RATESLIST_NAME,
			rating: input.rating,
			notify_new_seasons: Boolean(input.notifyNewSeasons),
			name: input.name,
			poster_path: normalizePosterSuffix(input.posterPath),
			vote_average: input.voteAverage ?? 0,
			rated_date: ratedDate
		},
		{ onConflict: 'user_id, tmdb_id, media_type, list_name' }
	);

	if (error) throw error;

	await deleteWatchlistTitle(supabase, userId, input.tmdbId, input.mediaType);
	return ratedDate;
}

export async function deleteRateTitle(
	supabase: SupabaseClient,
	userId: string,
	tmdbId: number,
	mediaType: MediaType
): Promise<void> {
	const { error } = await supabase
		.from('user_titles')
		.delete()
		.eq('user_id', userId)
		.eq('tmdb_id', tmdbId)
		.eq('media_type', mediaType)
		.eq('list_name', RATESLIST_NAME);

	if (error) throw error;
}

export async function updateNotifyNewSeasons(
	supabase: SupabaseClient,
	userId: string,
	tmdbId: number,
	mediaType: MediaType,
	notifyNewSeasons: boolean,
	lastNotifiedSeason?: number
): Promise<void> {
	const patch: Record<string, unknown> = {
		notify_new_seasons: notifyNewSeasons
	};
	if (typeof lastNotifiedSeason === 'number' && lastNotifiedSeason >= 0) {
		patch.last_notified_season = lastNotifiedSeason;
	}

	const { error } = await supabase
		.from('user_titles')
		.update(patch)
		.eq('user_id', userId)
		.eq('tmdb_id', tmdbId)
		.eq('media_type', mediaType)
		.eq('list_name', RATESLIST_NAME);

	if (error) throw error;
}

export interface UpsertEpisodeRatingInput {
	episodeTmdbId: number;
	showTmdbId: number;
	seasonNumber: number;
	episodeNumber: number;
	rating: number;
}

export async function upsertEpisodeRating(
	supabase: SupabaseClient,
	userId: string,
	input: UpsertEpisodeRatingInput
): Promise<string> {
	const ratedDate = new Date().toISOString();
	const { error } = await supabase.from('user_episode_ratings').upsert(
		{
			user_id: userId,
			show_tmdb_id: input.showTmdbId,
			season_number: input.seasonNumber,
			episode_number: input.episodeNumber,
			episode_tmdb_id: input.episodeTmdbId,
			rating: input.rating,
			rated_date: ratedDate
		},
		{ onConflict: 'user_id, episode_tmdb_id' }
	);

	if (error) throw error;
	return ratedDate;
}

export async function deleteEpisodeRating(
	supabase: SupabaseClient,
	userId: string,
	episodeTmdbId: number
): Promise<void> {
	const { error } = await supabase
		.from('user_episode_ratings')
		.delete()
		.eq('user_id', userId)
		.eq('episode_tmdb_id', episodeTmdbId);

	if (error) throw error;
}

export async function updateUserProvidersInProfile(
	supabase: SupabaseClient,
	userId: string,
	providersString: string
): Promise<void> {
	const { error } = await supabase
		.from('profiles')
		.upsert({ id: userId, providers_string: providersString });

	if (error) throw error;
}

export async function hasUserTitleInLists(
	supabase: SupabaseClient,
	userId: string,
	tmdbId: number,
	mediaType: MediaType
): Promise<{ inWatchlist: boolean; inRateslist: boolean }> {
	const { data, error } = await supabase
		.from('user_titles')
		.select('list_name')
		.eq('user_id', userId)
		.eq('tmdb_id', tmdbId)
		.eq('media_type', mediaType);

	if (error) throw error;

	let inWatchlist = false;
	let inRateslist = false;
	for (const row of data ?? []) {
		const listName = String((row as Record<string, unknown>).list_name ?? '');
		if (listName === WATCHLIST_NAME) inWatchlist = true;
		if (listName === RATESLIST_NAME) inRateslist = true;
	}

	return { inWatchlist, inRateslist };
}

export interface ExistingUserTitleMeta {
	isPinned: boolean;
	notifyNewSeasons: boolean;
	lastNotifiedSeason: number;
	createdAt: string;
	rating: number;
	ratedDate: string;
}

export async function fetchExistingTitleKeysMap(
	supabase: SupabaseClient,
	userId: string
): Promise<{
	watchlist: Map<string, ExistingUserTitleMeta>;
	rateslist: Map<string, ExistingUserTitleMeta>;
}> {
	const [watchlistRows, rateslistRows] = await Promise.all([
		fetchUserTitles(supabase, userId, WATCHLIST_NAME),
		fetchUserTitles(supabase, userId, RATESLIST_NAME)
	]);

	const watchlist = new Map<string, ExistingUserTitleMeta>();
	for (const row of watchlistRows) {
		watchlist.set(`${row.mediaType}:${row.tmdbId}`, {
			isPinned: row.isPinned,
			notifyNewSeasons: row.notifyNewSeasons,
			lastNotifiedSeason: row.lastNotifiedSeason,
			createdAt: row.createdAt,
			rating: row.rating,
			ratedDate: row.ratedDate
		});
	}

	const rateslist = new Map<string, ExistingUserTitleMeta>();
	for (const row of rateslistRows) {
		rateslist.set(`${row.mediaType}:${row.tmdbId}`, {
			isPinned: row.isPinned,
			notifyNewSeasons: row.notifyNewSeasons,
			lastNotifiedSeason: row.lastNotifiedSeason,
			createdAt: row.createdAt,
			rating: row.rating,
			ratedDate: row.ratedDate
		});
	}

	return { watchlist, rateslist };
}

export interface BulkUserTitleRecord {
	tmdbId: number;
	mediaType: MediaType;
	listName: typeof WATCHLIST_NAME | typeof RATESLIST_NAME;
	rating: number;
	isPinned: boolean;
	notifyNewSeasons: boolean;
	lastNotifiedSeason: number;
	name: string;
	posterPath: string | null;
	voteAverage: number;
	createdAt: string;
	ratedDate?: string;
}

export async function bulkUpsertImportedUserTitles(
	supabase: SupabaseClient,
	userId: string,
	records: BulkUserTitleRecord[]
): Promise<void> {
	if (records.length === 0) return;

	const payload = records.map((record) => {
		const row: Record<string, unknown> = {
			user_id: userId,
			tmdb_id: record.tmdbId,
			media_type: record.mediaType,
			list_name: record.listName,
			rating: record.rating,
			is_pinned: record.isPinned,
			notify_new_seasons: record.notifyNewSeasons,
			last_notified_season: Math.max(0, record.lastNotifiedSeason),
			name: record.name,
			poster_path: normalizePosterSuffix(record.posterPath),
			vote_average: record.voteAverage,
			created_at: record.createdAt
		};
		if (record.ratedDate) {
			row.rated_date = record.ratedDate;
		}
		return row;
	});

	const { error } = await supabase
		.from('user_titles')
		.upsert(payload, { onConflict: 'user_id, tmdb_id, media_type, list_name' });

	if (error) throw error;
}

export async function deleteWatchlistConflictsForRated(
	supabase: SupabaseClient,
	userId: string,
	ratedItems: Array<{ tmdbId: number; mediaType: MediaType }>
): Promise<void> {
	if (ratedItems.length === 0) return;

	const movieIds: number[] = [];
	const tvIds: number[] = [];
	for (const item of ratedItems) {
		if (item.mediaType === 'movie') {
			movieIds.push(item.tmdbId);
		} else {
			tvIds.push(item.tmdbId);
		}
	}

	const deletions: PromiseLike<{ error: unknown }>[] = [];
	if (movieIds.length > 0) {
		deletions.push(
			supabase
				.from('user_titles')
				.delete()
				.eq('user_id', userId)
				.eq('list_name', WATCHLIST_NAME)
				.eq('media_type', 'movie')
				.in('tmdb_id', movieIds)
		);
	}
	if (tvIds.length > 0) {
		deletions.push(
			supabase
				.from('user_titles')
				.delete()
				.eq('user_id', userId)
				.eq('list_name', WATCHLIST_NAME)
				.eq('media_type', 'tv')
				.in('tmdb_id', tvIds)
		);
	}

	const results = await Promise.all(deletions);
	for (const result of results) {
		if (result.error) throw result.error;
	}
}

export interface BulkEpisodeRatingRecord {
	episodeTmdbId: number;
	showTmdbId: number;
	seasonNumber: number;
	episodeNumber: number;
	rating: number;
	ratedDate: string;
	createdAt: string;
}

export async function bulkUpsertImportedEpisodeRatings(
	supabase: SupabaseClient,
	userId: string,
	records: BulkEpisodeRatingRecord[]
): Promise<void> {
	if (records.length === 0) return;

	const payload = records.map((record) => ({
		user_id: userId,
		show_tmdb_id: record.showTmdbId,
		season_number: record.seasonNumber,
		episode_number: record.episodeNumber,
		episode_tmdb_id: record.episodeTmdbId,
		rating: record.rating,
		rated_date: record.ratedDate,
		created_at: record.createdAt
	}));

	const { error } = await supabase
		.from('user_episode_ratings')
		.upsert(payload, { onConflict: 'user_id, episode_tmdb_id' });

	if (error) throw error;
}
