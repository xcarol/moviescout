import { isBotUserAgent } from '$lib/server/core/bot-detection';
import { loadTitleRoute } from '$lib/server/titles/title-loader';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals, request }) => {
	return loadTitleRoute('movie', params.id, locals.locale, locals.region, {
		skipOmdb: isBotUserAgent(request.headers.get('user-agent')),
		supabase: locals.supabase
	});
};
