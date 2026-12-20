import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';
import {
	fetchUserProfileDetails,
	isValidUuid
} from '$lib/server/community/community-repo';
import type { PublicUserProfileDetails } from '$lib/types/user';
import { error } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals }) => {
	const rawId = params.id.trim();
	if (!isValidUuid(rawId)) {
		error(404, 'Not found');
	}

	let userDetails: PublicUserProfileDetails = {
		profile: null,
		isPublic: false,
		isSelf: locals.user?.id === rawId,
		watchlistCount: 0,
		rateslistCount: 0,
		pinnedTitles: [],
		latestRatedTitles: []
	};
	let hasError = false;

	if (locals.supabase) {
		try {
			userDetails = await fetchUserProfileDetails(
				locals.supabase,
				rawId,
				locals.user?.id ?? null,
				locals.locale,
				locals.region
			);
		} catch {
			hasError = true;
		}
	}

	const displayName = userDetails.profile?.username || t(locals.locale, 'user');
	const isVisibleProfile = userDetails.profile !== null && userDetails.isPublic;
	const description = isVisibleProfile
		? `${t(locals.locale, 'watchlistTitle')}: ${userDetails.watchlistCount} · ${t(locals.locale, 'rateslistTitle')}: ${userDetails.rateslistCount}`
		: t(locals.locale, 'privateProfileMessage');

	return {
		targetUserId: rawId,
		userDetails,
		hasError,
		seo: {
			title: `${displayName} — ${APP_NAME}`,
			description,
			canonicalPath: `/user/${rawId}`,
			ogImage:
				isVisibleProfile && userDetails.profile?.avatarUrl
					? userDetails.profile.avatarUrl
					: featureGraphicUrl(locals.locale)
		}
	};
};
