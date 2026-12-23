import {
	RATESLIST_NAME,
	USER_PROFILE_RATED_LIMIT,
	WATCHLIST_NAME
} from '$lib/constants/app';
import type { SupportedLocale } from '$lib/i18n';
import type { MediaType } from '$lib/types/tmdb';
import type {
	CommunityUserSummary,
	PublicUserProfileDetails,
	UserTitleEntry
} from '$lib/types/user';
import type { SupabaseClient } from '@supabase/supabase-js';
import { getTitleLightMeta } from '../titles/tmdb-title-light';

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function isValidUuid(value: string): boolean {
	return UUID_REGEX.test(value.trim());
}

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

function mapProfileRow(row: Record<string, unknown>): CommunityUserSummary | null {
	const id = String(row.id ?? '').trim();
	if (!id) return null;
	return {
		id,
		username: String(row.username ?? '').trim(),
		avatarUrl: String(row.avatar_url ?? '').trim(),
		isPublic: Boolean(row.is_public),
		createdAt: row.created_at ? String(row.created_at) : undefined
	};
}

function mapUserTitleRow(row: Record<string, unknown>): UserTitleEntry | null {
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
		voteAverage:
			typeof row.vote_average === 'number'
				? row.vote_average
				: Number(row.vote_average ?? 0) || 0,
		rating: typeof row.rating === 'number' ? row.rating : Number(row.rating ?? 0) || 0,
		isPinned: Boolean(row.is_pinned),
		notifyNewSeasons: false,
		lastNotifiedSeason: 0,
		createdAt: row.created_at ? String(row.created_at) : '',
		ratedDate: row.rated_date ? String(row.rated_date) : ''
	};
}

async function enrichUserTitlesLight(
	entries: UserTitleEntry[],
	locale: SupportedLocale,
	region: string
): Promise<UserTitleEntry[]> {
	if (entries.length === 0) return entries;

	const metas = await Promise.all(
		entries.map((entry) =>
			getTitleLightMeta(entry.mediaType, entry.tmdbId, locale, region).catch(() => null)
		)
	);

	return entries.map((entry, idx) => {
		const meta = metas[idx];
		if (!meta) return entry;
		return {
			...entry,
			name: meta.title || entry.name,
			posterPath: meta.posterPath ?? entry.posterPath,
			voteAverage: meta.voteAverage > 0 ? meta.voteAverage : entry.voteAverage
		};
	});
}

export async function fetchFollowingIds(
	supabase: SupabaseClient,
	userId: string
): Promise<string[]> {
	const { data, error } = await supabase
		.from('user_follows')
		.select('following_id')
		.eq('follower_id', userId)
		.order('created_at', { ascending: false });

	if (error) throw error;
	if (!Array.isArray(data)) return [];

	return data
		.map((row) => String((row as Record<string, unknown>).following_id ?? '').trim())
		.filter(Boolean);
}

export async function fetchFollowingUsers(
	supabase: SupabaseClient,
	userId: string
): Promise<CommunityUserSummary[]> {
	const followingIds = await fetchFollowingIds(supabase, userId);
	if (followingIds.length === 0) return [];

	const { data, error } = await supabase
		.from('profiles')
		.select('id, username, avatar_url, is_public, created_at')
		.in('id', followingIds);

	if (error) throw error;

	const profileMap = new Map<string, CommunityUserSummary>();
	for (const raw of data ?? []) {
		if (!raw || typeof raw !== 'object') continue;
		const mapped = mapProfileRow(raw as Record<string, unknown>);
		if (mapped) profileMap.set(mapped.id, mapped);
	}

	return followingIds
		.map((id) => profileMap.get(id))
		.filter((profile): profile is CommunityUserSummary => Boolean(profile));
}

export async function followUser(
	supabase: SupabaseClient,
	followerId: string,
	targetUserId: string
): Promise<void> {
	if (!isValidUuid(targetUserId) || followerId === targetUserId) {
		throw new Error('INVALID_FOLLOW_TARGET');
	}

	const { error } = await supabase
		.from('user_follows')
		.upsert(
			{ follower_id: followerId, following_id: targetUserId },
			{ onConflict: 'follower_id, following_id', ignoreDuplicates: true }
		);

	if (error) throw error;
}

export async function unfollowUser(
	supabase: SupabaseClient,
	followerId: string,
	targetUserId: string
): Promise<void> {
	if (!isValidUuid(targetUserId)) {
		throw new Error('INVALID_FOLLOW_TARGET');
	}

	const { error } = await supabase
		.from('user_follows')
		.delete()
		.eq('follower_id', followerId)
		.eq('following_id', targetUserId);

	if (error) throw error;
}

export async function searchPublicUsers(
	supabase: SupabaseClient,
	query: string,
	excludeUserId?: string,
	limit = 20
): Promise<CommunityUserSummary[]> {
	const trimmed = query.trim();
	if (!trimmed) return [];

	const escaped = trimmed.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_');

	let request = supabase
		.from('profiles')
		.select('id, username, avatar_url, is_public, created_at')
		.eq('is_public', true)
		.ilike('username', `%${escaped}%`)
		.limit(limit);

	if (excludeUserId && isValidUuid(excludeUserId)) {
		request = request.neq('id', excludeUserId);
	}

	const { data, error } = await request;
	if (error) throw error;

	const users: CommunityUserSummary[] = [];
	for (const raw of data ?? []) {
		if (!raw || typeof raw !== 'object') continue;
		const mapped = mapProfileRow(raw as Record<string, unknown>);
		if (mapped) users.push(mapped);
	}

	return users;
}

// eslint-disable-next-line no-control-regex
const CONTROL_CHARS_REGEX = /[\u0000-\u001F\u007F]/;

export function isValidUsername(raw: string): boolean {
	const trimmed = raw.trim();
	return trimmed.length > 0 && trimmed.length <= 50 && !CONTROL_CHARS_REGEX.test(trimmed);
}

export async function updateProfileVisibility(
	supabase: SupabaseClient,
	userId: string,
	isPublic: boolean
): Promise<void> {
	const { error } = await supabase
		.from('profiles')
		.update({ is_public: isPublic })
		.eq('id', userId);

	if (error) throw error;
}

export async function updateProfileUsername(
	supabase: SupabaseClient,
	userId: string,
	username: string
): Promise<void> {
	const trimmed = username.trim();
	if (!isValidUsername(trimmed)) {
		throw new Error('INVALID_USERNAME');
	}

	const { error } = await supabase
		.from('profiles')
		.update({ username: trimmed })
		.eq('id', userId);

	if (error) throw error;
}

export async function fetchUserProfileDetails(
	supabase: SupabaseClient,
	targetUserId: string,
	viewerUserId: string | null,
	locale: SupportedLocale,
	region = 'US'
): Promise<PublicUserProfileDetails> {
	const isSelf = viewerUserId !== null && viewerUserId === targetUserId;

	const { data: profileRow, error: profileError } = await supabase
		.from('profiles')
		.select('id, username, avatar_url, is_public, created_at')
		.eq('id', targetUserId)
		.maybeSingle();

	if (profileError) throw profileError;

	const profile =
		profileRow && typeof profileRow === 'object'
			? mapProfileRow(profileRow as Record<string, unknown>)
			: null;

	const isPublic = profile?.isPublic ?? false;
	const isAllowed = profile !== null && (isPublic || isSelf);

	if (!isAllowed) {
		return {
			profile,
			isPublic: false,
			isSelf,
			watchlistCount: 0,
			rateslistCount: 0,
			pinnedTitles: [],
			latestRatedTitles: []
		};
	}

	const [watchlistCountRes, rateslistCountRes, pinnedRes, ratedRes] = await Promise.all([
		supabase
			.from('user_titles')
			.select('*', { count: 'exact', head: true })
			.eq('user_id', targetUserId)
			.eq('list_name', WATCHLIST_NAME),
		supabase
			.from('user_titles')
			.select('*', { count: 'exact', head: true })
			.eq('user_id', targetUserId)
			.eq('list_name', RATESLIST_NAME),
		supabase
			.from('user_titles')
			.select(
				'tmdb_id, media_type, rating, is_pinned, name, poster_path, vote_average, rated_date, created_at'
			)
			.eq('user_id', targetUserId)
			.eq('list_name', WATCHLIST_NAME)
			.eq('is_pinned', true)
			.order('created_at', { ascending: false }),
		supabase
			.from('user_titles')
			.select(
				'tmdb_id, media_type, rating, is_pinned, name, poster_path, vote_average, rated_date, created_at'
			)
			.eq('user_id', targetUserId)
			.eq('list_name', RATESLIST_NAME)
			.order('rated_date', { ascending: false })
			.limit(USER_PROFILE_RATED_LIMIT)
	]);

	if (watchlistCountRes.error) throw watchlistCountRes.error;
	if (rateslistCountRes.error) throw rateslistCountRes.error;
	if (pinnedRes.error) throw pinnedRes.error;
	if (ratedRes.error) throw ratedRes.error;

	const rawPinned = (pinnedRes.data ?? [])
		.map((r) => (r && typeof r === 'object' ? mapUserTitleRow(r as Record<string, unknown>) : null))
		.filter((item): item is UserTitleEntry => item !== null);

	const rawRated = (ratedRes.data ?? [])
		.map((r) => (r && typeof r === 'object' ? mapUserTitleRow(r as Record<string, unknown>) : null))
		.filter((item): item is UserTitleEntry => item !== null);

	const [pinnedTitles, latestRatedTitles] = await Promise.all([
		enrichUserTitlesLight(rawPinned, locale, region),
		enrichUserTitlesLight(rawRated, locale, region)
	]);

	return {
		profile,
		isPublic,
		isSelf,
		watchlistCount: watchlistCountRes.count ?? 0,
		rateslistCount: rateslistCountRes.count ?? 0,
		pinnedTitles,
		latestRatedTitles
	};
}
