import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { TmdbConfigError, TmdbUpstreamError } from '$lib/server/core/tmdb-client';
import { getTitleLightMeta } from '$lib/server/titles/tmdb-title-light';
import type { MediaType, TitleLightMeta } from '$lib/types/tmdb';

const MAX_BATCH_SIZE = 20;

interface LightBatchItem {
	id?: unknown;
	mediaType?: unknown;
}

export const POST: RequestHandler = async ({ request, locals }) => {
	let body: { items?: unknown };
	try {
		body = (await request.json()) as { items?: unknown };
	} catch {
		return json({ error: 'Invalid JSON payload' }, { status: 400 });
	}

	if (!Array.isArray(body.items)) {
		return json({ error: 'Expected items array' }, { status: 400 });
	}

	const uniqueTargets: { id: number; mediaType: MediaType; key: string }[] = [];
	const seen = new Set<string>();

	for (const raw of body.items as unknown[]) {
		if (uniqueTargets.length >= MAX_BATCH_SIZE) break;
		if (typeof raw !== 'object' || raw === null) continue;
		const item = raw as LightBatchItem;
		const id = Number(item.id);
		const mediaType =
			item.mediaType === 'movie' || item.mediaType === 'tv' ? item.mediaType : null;
		if (!mediaType || !Number.isSafeInteger(id) || id <= 0) continue;

		const key = `${mediaType}_${id}`;
		if (seen.has(key)) continue;
		seen.add(key);
		uniqueTargets.push({ id, mediaType, key });
	}

	if (uniqueTargets.length === 0) {
		return json({ meta: {} }, { headers: { 'cache-control': 'private, no-store' } });
	}

	try {
		const results = await Promise.all(
			uniqueTargets.map(async (target) => {
				try {
					const meta = await getTitleLightMeta(
						target.mediaType,
						target.id,
						locals.locale,
						locals.region
					);
					return [target.key, meta] as const;
				} catch (err) {
					if (err instanceof TmdbConfigError) throw err;
					return [target.key, null] as const;
				}
			})
		);

		const metaMap = new Map<string, TitleLightMeta>();
		for (const [key, val] of results) {
			if (val) {
				metaMap.set(key, val);
			}
		}
		const meta = Object.fromEntries(metaMap);

		return json(
			{ meta },
			{
				headers: {
					'cache-control': 'private, no-store'
				}
			}
		);
	} catch (err) {
		const status =
			err instanceof TmdbConfigError
				? 503
				: err instanceof TmdbUpstreamError
					? 502
					: 500;
		return json({ error: 'Failed to load light metadata' }, { status });
	}
};
