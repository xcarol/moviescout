import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';
import { fetchFollowingUsers } from '$lib/server/community/community-repo';
import type { CommunityUserSummary } from '$lib/types/user';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	let followingUsers: CommunityUserSummary[] = [];
	let hasError = false;

	if (locals.user && locals.supabase && locals.profile?.isPublic) {
		try {
			followingUsers = await fetchFollowingUsers(locals.supabase, locals.user.id);
		} catch {
			hasError = true;
		}
	}

	return {
		followingUsers,
		hasError,
		seo: {
			title: `${t(locals.locale, 'followingTab')} — ${APP_NAME}`,
			description: t(locals.locale, 'emptyFollowingGuestMessage'),
			canonicalPath: '/following',
			ogImage: featureGraphicUrl(locals.locale)
		}
	};
};
