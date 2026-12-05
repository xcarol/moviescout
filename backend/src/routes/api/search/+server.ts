import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { TmdbConfigError, TmdbUpstreamError } from '$lib/server/core/tmdb-client';
import { searchAll } from '$lib/server/discovery/tmdb-search';

export const GET: RequestHandler = async ({ url, locals }) => {
	const query = url.searchParams.get('q')?.trim() ?? '';
	if (!query) {
		return json(
			{ query: '', items: [] },
			{
				headers: {
					'cache-control': 'private, no-store'
				}
			}
		);
	}

	try {
		const items = await searchAll(query, locals.locale);
		return json(
			{ query, items },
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
		return json({ error: 'Failed to search catalog' }, { status });
	}
};
