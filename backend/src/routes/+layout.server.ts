import { fetchAllUserLists } from '$lib/server/watchlist/user-titles-repo';
import type { UserEpisodeRating, UserTitleEntry } from '$lib/types/user';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	let watchlist: UserTitleEntry[] = [];
	let rateslist: UserTitleEntry[] = [];
	let episodeRatings: UserEpisodeRating[] = [];

	if (locals.user && locals.supabase) {
		try {
			const lists = await fetchAllUserLists(locals.supabase, locals.user.id);
			watchlist = lists.watchlist;
			rateslist = lists.rateslist;
			episodeRatings = lists.episodeRatings;
		} catch {
			watchlist = [];
			rateslist = [];
			episodeRatings = [];
		}
	}

	return {
		locale: locals.locale,
		region: locals.region,
		detectedRegion: locals.detectedRegion,
		hasManualRegion: locals.hasManualRegion,
		providerIds: locals.providerIds,
		user: locals.user,
		watchlist,
		rateslist,
		episodeRatings
	};
};
