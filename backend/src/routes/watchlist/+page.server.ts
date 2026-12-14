import type { PageServerLoad } from './$types';
import { APP_NAME } from '$lib/constants/app';
import { featureGraphicUrl } from '$lib/constants/urls';
import { t } from '$lib/i18n';
import {
	getActiveRegionProviderIds,
	getRegionProviders
} from '$lib/server/discovery/tmdb-providers';

export const load: PageServerLoad = async ({ locals }) => {
	let enabledProviderIds: number[] = [];
	if (locals.providerIds.length > 0) {
		try {
			const regionProviders = await getRegionProviders(locals.locale, locals.region);
			enabledProviderIds = getActiveRegionProviderIds(locals.providerIds, regionProviders);
		} catch {
			enabledProviderIds = [...locals.providerIds];
		}
	}

	return {
		enabledProviderIds,
		seo: {
			title: `${t(locals.locale, 'watchlistTitle')} — ${APP_NAME}`,
			description: t(locals.locale, 'emptyWatchlistMessage'),
			canonicalPath: '/watchlist',
			ogImage: featureGraphicUrl(locals.locale)
		}
	};
};
