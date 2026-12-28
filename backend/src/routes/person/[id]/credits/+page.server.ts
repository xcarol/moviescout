import { error } from '@sveltejs/kit';
import { parseTmdbId } from '$lib/server/core/tmdb-client';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';
import { buildPersonCreditsSeo } from '$lib/server/people/person-seo';
import { getPersonDetails } from '$lib/server/people/tmdb-people';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, url, locals }) => {
	const id = parseTmdbId(params.id);
	if (!id) {
		error(404, 'Not found');
	}

	const [person, regionProviders] = await Promise.all([
		getPersonDetails(id, locals.locale, locals.region),
		locals.providerIds.length > 0
			? getRegionProviders(locals.locale, locals.region)
			: Promise.resolve([])
	]);

	if (!person) {
		error(404, 'Not found');
	}

	const enabledProviderIds =
		locals.providerIds.length > 0
			? getActiveRegionProviderIds(locals.providerIds, regionProviders)
			: [];

	const initialRole: 'cast' | 'crew' =
		url.searchParams.get('role') === 'crew' ? 'crew' : 'cast';
	const seo = buildPersonCreditsSeo(person, locals.locale, initialRole);

	return {
		person: {
			id: person.id,
			name: person.name,
			castCredits: person.castCredits,
			crewCredits: person.crewCredits
		},
		initialRole,
		enabledProviderIds,
		seo
	};
};
