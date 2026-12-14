import { redirect } from '@sveltejs/kit';
import { buildLandingSeo } from '$lib/server/core/seo';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	if (locals.user) {
		redirect(302, '/watchlist');
	}

	return {
		seo: buildLandingSeo(locals.locale)
	};
};
