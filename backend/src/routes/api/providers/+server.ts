import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { TmdbConfigError, TmdbUpstreamError } from '$lib/server/core/tmdb-client';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';

export const GET: RequestHandler = async ({ locals }) => {
	try {
		const providers = await getRegionProviders(locals.locale, locals.region);
		const enabledIds = getActiveRegionProviderIds(locals.providerIds, providers);

		return json(
			{
				region: locals.region,
				providers,
				enabledIds
			},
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
		return json({ error: 'Failed to load providers' }, { status });
	}
};
