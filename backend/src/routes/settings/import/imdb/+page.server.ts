import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';
import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';

export const load: PageServerLoad = async ({ locals }) => {
	if (!locals.user) {
		redirect(302, '/login?next=/settings/import/imdb');
	}

	return {
		seo: {
			title: `${t(locals.locale, 'imdbImport')} — ${APP_NAME}`,
			description: t(locals.locale, 'settingsImdbSubtitle'),
			canonicalPath: '/settings/import/imdb',
			ogImage: featureGraphicUrl(locals.locale)
		}
	};
};
