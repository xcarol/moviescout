import { fetchFollowingIds } from '$lib/server/community/community-repo';
import { fetchAllUserLists } from '$lib/server/watchlist/user-titles-repo';
import type { UserEpisodeRating, UserTitleEntry } from '$lib/types/user';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	let watchlist: UserTitleEntry[] = [];
	let rateslist: UserTitleEntry[] = [];
	let episodeRatings: UserEpisodeRating[] = [];
	let followingIds: string[] = [];

	if (locals.user && locals.supabase) {
		const [listsResult, followsResult] = await Promise.allSettled([
			fetchAllUserLists(locals.supabase, locals.user.id),
			fetchFollowingIds(locals.supabase, locals.user.id)
		]);

		if (listsResult.status === 'fulfilled') {
			watchlist = listsResult.value.watchlist;
			rateslist = listsResult.value.rateslist;
			episodeRatings = listsResult.value.episodeRatings;
		}
		if (followsResult.status === 'fulfilled') {
			followingIds = followsResult.value;
		}
	}

	return {
		locale: locals.locale,
		region: locals.region,
		detectedRegion: locals.detectedRegion,
		hasManualRegion: locals.hasManualRegion,
		providerIds: locals.providerIds,
		showCommunityTab: locals.showCommunityTab,
		user: locals.user,
		profile: locals.profile,
		watchlist,
		rateslist,
		episodeRatings,
		followingIds
	};
};
