import { COMMENT_MAX_LENGTH } from '$lib/constants/app';
import {
	deleteTitleComment,
	fetchTitleComments,
	upsertTitleComment
} from '$lib/server/titles/comments-repo';
import type { MediaType } from '$lib/types/tmdb';
import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

function isMediaType(val: unknown): val is MediaType {
	return val === 'movie' || val === 'tv';
}

function parsePositiveId(val: unknown): number | null {
	const num = Number(val);
	return Number.isSafeInteger(num) && num > 0 ? num : null;
}

export const GET: RequestHandler = async ({ url, locals }) => {
	if (!locals.supabase) {
		return json({ comments: [] }, { headers: NO_STORE_HEADERS });
	}

	const mediaType = url.searchParams.get('mediaType');
	const tmdbId = parsePositiveId(url.searchParams.get('tmdbId'));
	if (!isMediaType(mediaType) || !tmdbId) {
		return json({ error: 'Invalid title parameters' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		const comments = await fetchTitleComments(locals.supabase, mediaType, tmdbId);
		return json({ comments }, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to fetch comments' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
};

export const PUT: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const mediaType = body.mediaType;
	const tmdbId = parsePositiveId(body.tmdbId);
	const rawComment = typeof body.comment === 'string' ? body.comment.trim() : '';
	const isPublic = typeof body.isPublic === 'boolean' ? body.isPublic : false;

	if (!isMediaType(mediaType) || !tmdbId) {
		return json({ error: 'Invalid title parameters' }, { status: 400, headers: NO_STORE_HEADERS });
	}
	if (rawComment.length === 0 || rawComment.length > COMMENT_MAX_LENGTH) {
		return json({ error: 'Invalid comment length' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		const comment = await upsertTitleComment(locals.supabase, {
			userId: locals.user.id,
			mediaType,
			tmdbId,
			comment: rawComment,
			isPublic
		});
		return json({ comment }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to save comment' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};

export const DELETE: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const mediaType = body.mediaType;
	const tmdbId = parsePositiveId(body.tmdbId);
	if (!isMediaType(mediaType) || !tmdbId) {
		return json({ error: 'Invalid title parameters' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await deleteTitleComment(locals.supabase, {
			userId: locals.user.id,
			mediaType,
			tmdbId
		});
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json(
			{ error: 'Failed to delete comment' },
			{ status: 500, headers: NO_STORE_HEADERS }
		);
	}
};
