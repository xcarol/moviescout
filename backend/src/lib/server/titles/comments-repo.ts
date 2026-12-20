import { COMMENT_MAX_LENGTH } from '$lib/constants/app';
import type { MediaType } from '$lib/types/tmdb';
import type { TitleComment } from '$lib/types/user';
import type { SupabaseClient } from '@supabase/supabase-js';

const COMMENT_SELECT =
	'id, user_id, tmdb_id, media_type, comment, is_public, created_at, updated_at, profiles(username, is_public)';

function mapCommentRow(row: Record<string, unknown>): TitleComment | null {
	const id = String(row.id ?? '').trim();
	const userId = String(row.user_id ?? '').trim();
	const tmdbId = Number(row.tmdb_id ?? 0);
	const rawType = String(row.media_type ?? '');
	if (
		!id ||
		!userId ||
		!Number.isSafeInteger(tmdbId) ||
		tmdbId <= 0 ||
		(rawType !== 'movie' && rawType !== 'tv')
	) {
		return null;
	}

	const rawProfile = row.profiles;
	const profileObj = Array.isArray(rawProfile)
		? ((rawProfile[0] ?? null) as Record<string, unknown> | null)
		: rawProfile && typeof rawProfile === 'object'
			? (rawProfile as Record<string, unknown>)
			: null;

	const rawUsername =
		profileObj && typeof profileObj.username === 'string' ? profileObj.username.trim() : '';

	return {
		id,
		userId,
		username: rawUsername || null,
		authorIsPublic: Boolean(profileObj?.is_public),
		tmdbId,
		mediaType: rawType as MediaType,
		comment: String(row.comment ?? ''),
		isPublic: Boolean(row.is_public),
		createdAt: String(row.created_at ?? ''),
		updatedAt: String(row.updated_at ?? row.created_at ?? '')
	};
}

export async function fetchTitleComments(
	supabase: SupabaseClient,
	mediaType: MediaType,
	tmdbId: number
): Promise<TitleComment[]> {
	const { data, error } = await supabase
		.from('user_comments')
		.select(COMMENT_SELECT)
		.eq('media_type', mediaType)
		.eq('tmdb_id', tmdbId)
		.order('created_at', { ascending: false });

	if (error) throw error;
	if (!Array.isArray(data)) return [];

	const comments: TitleComment[] = [];
	for (const raw of data) {
		if (!raw || typeof raw !== 'object') continue;
		const mapped = mapCommentRow(raw as Record<string, unknown>);
		if (mapped) comments.push(mapped);
	}
	return comments;
}

export interface UpsertTitleCommentInput {
	userId: string;
	mediaType: MediaType;
	tmdbId: number;
	comment: string;
	isPublic: boolean;
}

export async function upsertTitleComment(
	supabase: SupabaseClient,
	input: UpsertTitleCommentInput
): Promise<TitleComment> {
	const trimmed = input.comment.trim();
	if (trimmed.length === 0 || trimmed.length > COMMENT_MAX_LENGTH) {
		throw new Error('INVALID_COMMENT_LENGTH');
	}

	const { data, error } = await supabase
		.from('user_comments')
		.upsert(
			{
				user_id: input.userId,
				tmdb_id: input.tmdbId,
				media_type: input.mediaType,
				comment: trimmed,
				is_public: input.isPublic,
				updated_at: new Date().toISOString()
			},
			{ onConflict: 'user_id, tmdb_id, media_type' }
		)
		.select(COMMENT_SELECT)
		.single();

	if (error) throw error;

	const mapped = mapCommentRow((data ?? {}) as Record<string, unknown>);
	if (!mapped) {
		throw new Error('INVALID_COMMENT_RESPONSE');
	}
	return mapped;
}

export async function deleteTitleComment(
	supabase: SupabaseClient,
	input: { userId: string; mediaType: MediaType; tmdbId: number }
): Promise<void> {
	const { error } = await supabase
		.from('user_comments')
		.delete()
		.eq('user_id', input.userId)
		.eq('media_type', input.mediaType)
		.eq('tmdb_id', input.tmdbId);

	if (error) throw error;
}
