import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl, SITE_URL } from '$lib/constants/urls';
import { t, tw, type SupportedLocale } from '$lib/i18n';

export function buildSearchSeo(locale: SupportedLocale, query: string) {
	const clean = query.trim();
	const baseLabel = t(locale, 'searchTitle');
	const title = clean ? `${clean} — ${baseLabel} — ${APP_NAME}` : `${baseLabel} — ${APP_NAME}`;
	const description = tw(locale, 'landingFeatureOrganizeDesc');
	const canonicalPath = '/search';
	const ogImage = featureGraphicUrl(locale);

	return {
		title,
		description,
		canonicalPath,
		ogImage,
		robots: clean ? 'noindex, follow' : undefined,
		jsonLd: {
			'@context': 'https://schema.org',
			'@type': 'SearchResultsPage',
			name: title,
			url: `${SITE_URL}${canonicalPath}`,
			description
		}
	};
}
