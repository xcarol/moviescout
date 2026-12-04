import { APP_NAME } from '$lib/constants/app';
import {
	DISCOVERY_MODE_LABEL_KEYS,
	DISCOVERY_THEME_DEFINITIONS,
	toDiscoverySearchParams
} from '$lib/constants/discovery';
import { featureGraphicUrl, SITE_URL } from '$lib/constants/urls';
import { t, tw, type SupportedLocale } from '$lib/i18n';
import type { DiscoveryOptions } from '$lib/types/tmdb';

export function buildDiscoverSeo(locale: SupportedLocale, options: DiscoveryOptions) {
	const parts: string[] = [t(locale, 'discoverlistTitle')];
	if (options.theme !== 'any') {
		parts.push(t(locale, DISCOVERY_THEME_DEFINITIONS[options.theme].labelKey));
	}
	if (options.mode !== 'forYou') {
		parts.push(t(locale, DISCOVERY_MODE_LABEL_KEYS[options.mode]));
	}

	const title = `${parts.join(' · ')} — ${APP_NAME}`;
	const description = tw(locale, 'landingSubtitle');
	const search = toDiscoverySearchParams(options).toString();
	const canonicalPath = search ? `/discover?${search}` : '/discover';
	const ogImage = featureGraphicUrl(locale);

	return {
		title,
		description,
		canonicalPath,
		ogImage,
		jsonLd: {
			'@context': 'https://schema.org',
			'@type': 'CollectionPage',
			name: title,
			url: `${SITE_URL}${canonicalPath}`,
			description
		}
	};
}
