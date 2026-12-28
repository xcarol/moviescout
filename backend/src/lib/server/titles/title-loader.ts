import { selectDetailCrew } from '$lib/utils/credits';
import type { SupportedLocale } from '$lib/i18n';
import type { MediaType } from '$lib/types/tmdb';
import type { TitleComment } from '$lib/types/user';
import type { SupabaseClient } from '@supabase/supabase-js';
import { error } from '@sveltejs/kit';
import { getOmdbRatings } from '../core/omdb';
import { parseTmdbId } from '../core/tmdb-client';
import { fetchTitleComments } from './comments-repo';
import { buildTitleSeo } from './title-seo';
import { getTitleDetails } from './tmdb-titles';

export async function loadTitleRoute(
	mediaType: MediaType,
	rawId: string,
	locale: SupportedLocale,
	region: string,
	options?: { skipOmdb?: boolean; supabase?: SupabaseClient | null }
) {
	const id = parseTmdbId(rawId);
	if (!id) {
		error(404, 'Not found');
	}

	const [details, comments] = await Promise.all([
		getTitleDetails(mediaType, id, locale, region),
		options?.supabase
			? fetchTitleComments(options.supabase, mediaType, id).catch(() => [] as TitleComment[])
			: Promise.resolve([] as TitleComment[])
	]);
	if (!details) {
		error(404, 'Not found');
	}

	const seo = buildTitleSeo(details);
	const omdbRatings = options?.skipOmdb ? [] : await getOmdbRatings(details.imdbId);

	return {
		details: {
			...details,
			cast: details.cast.slice(0, 20),
			crew: selectDetailCrew(details.crew, 20),
			recommendations: details.recommendations.slice(0, 20),
			omdbRatings
		},
		comments,
		seo
	};
}
