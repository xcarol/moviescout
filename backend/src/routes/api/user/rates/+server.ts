import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { SEEN_RATING } from '$lib/constants/app';
import {
	deleteRateTitle,
	updateNotifyNewSeasons,
	upsertRateTitle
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

function isValidRating(val: unknown): val is number {
	if (typeof val !== 'number' || !Number.isFinite(val)) return false;
	if (val === SEEN_RATING) return true;
	return val >= 1 && val <= 10 && Number.isInteger(Math.round(val * 100) / 50);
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
	const rating = body.rating;
	if (!tmdbId || !isMediaType(mediaType) || !isValidRating(rating)) {
		return json({ error: 'Invalid rating payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		const ratedDate = await upsertRateTitle(locals.supabase, locals.user.id, {
			tmdbId,
			mediaType,
			rating,
			name: typeof body.name === 'string' ? body.name : '',
			posterPath: typeof body.posterPath === 'string' ? body.posterPath : null,
			voteAverage: typeof body.voteAverage === 'number' ? body.voteAverage : 0,
			notifyNewSeasons: Boolean(body.notifyNewSeasons),
			ratedDate: typeof body.ratedDate === 'string' ? body.ratedDate : undefined
		});

		return json({ ok: true, ratedDate }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to save rating' }, { status: 500, headers: NO_STORE_HEADERS });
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
	if (!tmdbId || !isMediaType(mediaType) || typeof body.notifyNewSeasons !== 'boolean') {
		return json({ error: 'Invalid notify payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await updateNotifyNewSeasons(
			locals.supabase,
			locals.user.id,
			tmdbId,
			mediaType,
			body.notifyNewSeasons,
			typeof body.lastNotifiedSeason === 'number' ? body.lastNotifiedSeason : undefined
		);

		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to update notification flag' }, { status: 500, headers: NO_STORE_HEADERS });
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
		await deleteRateTitle(locals.supabase, locals.user.id, tmdbId, mediaType);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to delete rating' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
