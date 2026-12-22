import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { importSingleImdbEntry } from '$lib/server/import/imdb-import';
import type { ImdbImportMode } from '$lib/types/import';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

function isImportMode(value: unknown): value is ImdbImportMode {
	return value === 'watchlist' || value === 'rates';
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

	const imdbId = typeof body.imdbId === 'string' ? body.imdbId.trim() : '';
	const mode = body.mode;
	if (!/^tt\d+$/i.test(imdbId) || !isImportMode(mode)) {
		return json({ error: 'Invalid import entry' }, { status: 400, headers: NO_STORE_HEADERS });
	}

	const rating =
		body.rating === null || body.rating === undefined ? null : Number(body.rating);
	const ratedDate = typeof body.ratedDate === 'string' ? body.ratedDate : null;

	try {
		const status = await importSingleImdbEntry(
			locals.supabase,
			locals.user.id,
			{ imdbId, mode, rating, ratedDate },
			locals.locale
		);
		return json({ status }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ status: 'failed' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
