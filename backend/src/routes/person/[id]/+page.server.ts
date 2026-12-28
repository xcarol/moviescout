import { error } from '@sveltejs/kit';
import { parseTmdbId } from '$lib/server/core/tmdb-client';
import { buildPersonSeo } from '$lib/server/people/person-seo';
import { getPersonDetails } from '$lib/server/people/tmdb-people';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals }) => {
	const id = parseTmdbId(params.id);
	if (!id) {
		error(404, 'Not found');
	}

	const person = await getPersonDetails(id, locals.locale, locals.region);
	if (!person) {
		error(404, 'Not found');
	}

	const seo = buildPersonSeo(person);

	return {
		person: {
			...person,
			alsoKnownAs: [],
			images: person.images.slice(0, 10),
			taggedImages: person.taggedImages.slice(0, 10),
			castCredits: person.castCredits.slice(0, 24),
			crewCredits: person.crewCredits.slice(0, 24)
		},
		totalCastCount: person.castCredits.length,
		totalCrewCount: person.crewCredits.length,
		seo
	};
};
