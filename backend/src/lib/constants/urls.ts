import { FEATURE_GRAPHIC_LANGS } from '$lib/i18n/generated/feature-graphics';

export type TmdbImageSize = 'w45' | 'w185' | 'w300' | 'w500' | 'w780' | 'original';

export const TMDB_IMAGE_SIZE = {
	w45: 'w45',
	w185: 'w185',
	w300: 'w300',
	w500: 'w500',
	w780: 'w780',
	original: 'original'
} as const satisfies Record<TmdbImageSize, TmdbImageSize>;

export const SITE_URL = 'https://moviescout.xicra.com';
export const DEFAULT_OG_IMAGE_URL = `${SITE_URL}/imatge-destacada.png`;

const FEATURE_GRAPHIC_LANG_SET = new Set<string>(FEATURE_GRAPHIC_LANGS);

export function featureGraphicAssetPath(locale?: string | null): string {
	const baseLang = locale?.trim().split(/[-_]/)[0]?.toLowerCase();
	if (baseLang && FEATURE_GRAPHIC_LANG_SET.has(baseLang)) {
		return `/assets/imatge-destacada-${baseLang}.png`;
	}
	return '/imatge-destacada.png';
}

export function featureGraphicUrl(locale?: string | null): string {
	return `${SITE_URL}${featureGraphicAssetPath(locale)}`;
}

export const GOOGLE_PLAY_URL =
	'https://play.google.com/store/apps/details?id=com.xicra.moviescout';
export const GITHUB_REPO_URL = 'https://github.com/xcarol/moviescout';

export const TMDB_API_BASE_URL = 'https://api.themoviedb.org/3';
export const TMDB_API_V4_BASE_URL = 'https://api.themoviedb.org/4';
export const TMDB_WEB_URL = 'https://www.themoviedb.org';
export const TMDB_AUTH_ACCESS_URL = 'https://www.themoviedb.org/auth/access';
export const TMDB_IMAGE_BASE_URL = 'https://image.tmdb.org/t/p';
export const GRAVATAR_BASE_URL = 'https://www.gravatar.com/avatar';
export const JUSTWATCH_WEB_URL = 'https://www.justwatch.com';
export const OMDB_API_URL = 'https://www.omdbapi.com/';
export const IMDB_WEB_URL = 'https://www.imdb.com';
export const YOUTUBE_EMBED_BASE_URL = 'https://www.youtube-nocookie.com/embed';

export const PRIVACY_POLICY_PATH = '/privacy.html';
export const TERMS_OF_SERVICE_PATH = '/terms.html';

export const LOGO_ICON_ASSET = '/assets/logo-icon.png';
export const GOOGLE_LOGO_ASSET = '/assets/google-logo.png';
export const TMDB_LOGO_ASSET = '/assets/tmdb-logo.png';
export const ERROR_NETWORK_ASSET = '/assets/error-network.png';
export const EMPTY_SEARCH_ASSET = '/assets/empty-search.png';
export const EMPTY_WATCHLIST_ASSET = '/assets/empty-watchlist.png';
export const EMPTY_RATES_ASSET = '/assets/empty-rates.png';
export const EMPTY_COMMUNITY_ASSET = '/assets/empty-community.png';
export const PROVIDER_PLACEHOLDER_ASSET = '/assets/provider-placeholder.png';

export function tmdbImageUrl(path: string, size: TmdbImageSize = 'w500'): string {
	const normalizedPath = path.startsWith('/') ? path : `/${path}`;
	return `${TMDB_IMAGE_BASE_URL}/${size}${normalizedPath}`;
}

export function youtubeEmbedUrl(key: string): string {
	return `${YOUTUBE_EMBED_BASE_URL}/${key}?autoplay=1&rel=0`;
}
