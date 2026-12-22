import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';
import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';
import { readTmdbSessionCookie } from '$lib/server/import/tmdb-oauth';

export const load: PageServerLoad = async ({ locals, cookies, url }) => {
	if (!locals.user) {
		redirect(302, '/login?next=/settings/import/tmdb');
	}

	const session = await readTmdbSessionCookie(cookies, locals.user.id);

	return {
		tmdbAccount: session?.account ?? null,
		authError: url.searchParams.get('error') === '1',
		seo: {
			title: `${t(locals.locale, 'tmdbImportScreenTitle')} — ${APP_NAME}`,
			description: t(locals.locale, 'settingsTmdbSubtitle'),
			canonicalPath: '/settings/import/tmdb',
			ogImage: featureGraphicUrl(locals.locale)
		}
	};
};
