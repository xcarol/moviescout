import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	deleteWatchlistTitle,
	PinLimitReachedError,
	updatePinned,
	upsertWatchlistTitle
} from '$lib/server/watchlist/user-titles-repo';
import type { MediaType } from '$lib/types/tmdb';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

function isMediaType(val: unknown): val is MediaType {
	return val === 'movie' || val === 'tv';
}

function parsePositiveId(val: unknown): number | null {
	const num = Number(val);
	return Number.isSafeInteger(num) && num > 0 ? num : null;
}

export const POST: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const tmdbId = parsePositiveId(body.tmdbId);
	const mediaType = body.mediaType;
	if (!tmdbId || !isMediaType(mediaType)) {
		return json({ error: 'Invalid title parameters' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await upsertWatchlistTitle(locals.supabase, locals.user.id, {
			tmdbId,
			mediaType,
			name: typeof body.name === 'string' ? body.name : '',
			posterPath: typeof body.posterPath === 'string' ? body.posterPath : null,
			voteAverage: typeof body.voteAverage === 'number' ? body.voteAverage : 0,
			lastNotifiedSeason:
				typeof body.lastNotifiedSeason === 'number' ? body.lastNotifiedSeason : 0
		});

		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to update watchlist' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};

export const PATCH: RequestHandler = async ({ request, locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	let body: Record<string, unknown>;
	try {
		body = (await request.json()) as Record<string, unknown>;
	} catch {
		return json({ error: 'Invalid JSON' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const tmdbId = parsePositiveId(body.tmdbId);
	const mediaType = body.mediaType;
	if (!tmdbId || !isMediaType(mediaType) || typeof body.isPinned !== 'boolean') {
		return json({ error: 'Invalid pin payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await updatePinned(locals.supabase, locals.user.id, tmdbId, mediaType, body.isPinned);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch (err) {
		if (err instanceof PinLimitReachedError) {
			return json(
				{ error: 'PIN_LIMIT_REACHED' },
				{ status: 409, headers: NO_STORE_HEADERS }
			);
		}
		return json({ error: 'Failed to update pin' }, { status: 500, headers: NO_STORE_HEADERS });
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

	const tmdbId = parsePositiveId(body.tmdbId);
	const mediaType = body.mediaType;
	if (!tmdbId || !isMediaType(mediaType)) {
		return json({ error: 'Invalid title parameters' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await deleteWatchlistTitle(locals.supabase, locals.user.id, tmdbId, mediaType);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to remove from watchlist' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
