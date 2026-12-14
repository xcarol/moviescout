import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import {
	deleteEpisodeRating,
	upsertEpisodeRating
} from '$lib/server/watchlist/user-titles-repo';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

function parsePositiveId(val: unknown): number | null {
	const num = Number(val);
	return Number.isSafeInteger(num) && num > 0 ? num : null;
}

function parseNonNegativeInt(val: unknown): number | null {
	const num = Number(val);
	return Number.isSafeInteger(num) && num >= 0 ? num : null;
}

function isValidEpisodeRating(val: unknown): val is number {
	if (typeof val !== 'number' || !Number.isFinite(val)) return false;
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

	const episodeTmdbId = parsePositiveId(body.episodeTmdbId);
	const showTmdbId = parsePositiveId(body.showTmdbId);
	const seasonNumber = parseNonNegativeInt(body.seasonNumber);
	const episodeNumber = parsePositiveId(body.episodeNumber);
	const rating = body.rating;

	if (
		!episodeTmdbId ||
		!showTmdbId ||
		seasonNumber === null ||
		!episodeNumber ||
		!isValidEpisodeRating(rating)
	) {
		return json({ error: 'Invalid episode rating payload' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		const ratedDate = await upsertEpisodeRating(locals.supabase, locals.user.id, {
			episodeTmdbId,
			showTmdbId,
			seasonNumber,
			episodeNumber,
			rating
		});

		return json({ ok: true, ratedDate }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to save episode rating' }, { status: 500, headers: NO_STORE_HEADERS });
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

	const episodeTmdbId = parsePositiveId(body.episodeTmdbId);
	if (!episodeTmdbId) {
		return json({ error: 'Invalid episodeTmdbId' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	try {
		await deleteEpisodeRating(locals.supabase, locals.user.id, episodeTmdbId);
		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to delete episode rating' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
