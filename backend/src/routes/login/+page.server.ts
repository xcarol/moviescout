import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';
import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';
import { sanitizeNextPath } from '$lib/server/core/routing';

export const load: PageServerLoad = async ({ url, locals }) => {
	const next = sanitizeNextPath(url.searchParams.get('next'), '/watchlist');

	if (locals.user) {
		redirect(302, next);
	}

	const authError = url.searchParams.get('error') === '1';

	return {
		next,
		authError,
		seo: {
			title: `${t(locals.locale, 'loginTitle')} — ${APP_NAME}`,
			description: t(locals.locale, 'loginSubtitle'),
			canonicalPath: '/login',
			ogImage: featureGraphicUrl(locals.locale)
		}
	};
};
