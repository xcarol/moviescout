import { error } from '@sveltejs/kit';
import { parseTmdbId } from '$lib/server/core/tmdb-client';
import { buildTitleCreditsSeo } from '$lib/server/titles/title-seo';
import { getTitleDetails } from '$lib/server/titles/tmdb-titles';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, url, locals }) => {
	const id = parseTmdbId(params.id);
	if (!id) {
		error(404, 'Not found');
	}

	const details = await getTitleDetails('movie', id, locals.locale, locals.region);
	if (!details) {
		error(404, 'Not found');
	}

	const initialRole: 'cast' | 'crew' =
		url.searchParams.get('role') === 'crew' ? 'crew' : 'cast';
	const seo = buildTitleCreditsSeo(details, locals.locale, initialRole);

	return {
		details: {
			id: details.id,
			title: details.title,
			cast: details.cast,
			crew: details.crew
		},
		initialRole,
		seo
	};
};
