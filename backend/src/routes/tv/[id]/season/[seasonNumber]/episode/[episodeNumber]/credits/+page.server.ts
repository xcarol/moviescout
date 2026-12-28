import { error } from '@sveltejs/kit';
import { parseTmdbId } from '$lib/server/core/tmdb-client';
import { buildEpisodeCreditsSeo } from '$lib/server/seasons/season-seo';
import {
	getEpisodeDetails,
	parseEpisodeNumber,
	parseSeasonNumber
} from '$lib/server/seasons/tmdb-seasons';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, url, locals }) => {
	const tvId = parseTmdbId(params.id);
	const seasonNumber = parseSeasonNumber(params.seasonNumber);
	const episodeNumber = parseEpisodeNumber(params.episodeNumber);

	if (!tvId || seasonNumber === null || !episodeNumber) {
		error(404, 'Not found');
	}

	const episode = await getEpisodeDetails(
		tvId,
		seasonNumber,
		episodeNumber,
		locals.locale,
		locals.region
	);
	if (!episode) {
		error(404, 'Not found');
	}

	const initialRole: 'cast' | 'crew' =
		url.searchParams.get('role') === 'crew' ? 'crew' : 'cast';
	const seo = buildEpisodeCreditsSeo(episode, locals.locale, initialRole);

	return {
		episode: {
			tvId: episode.tvId,
			seriesName: episode.seriesName,
			seasonNumber: episode.seasonNumber,
			seasonName: episode.seasonName,
			episodeNumber: episode.episodeNumber,
			name: episode.name,
			cast: episode.cast,
			crew: episode.crew
		},
		initialRole,
		seo
	};
};
