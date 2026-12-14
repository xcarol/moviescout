import { error, redirect } from '@sveltejs/kit';
import { parseTmdbId } from './tmdb-client';

export function redirectToCanonicalEntity(basePath: string, rawId: string): never {
	const id = parseTmdbId(rawId);
	if (!id) {
		error(404, 'Not found');
	}
	redirect(302, `${basePath}/${id}`);
}

export function sanitizeNextPath(
	raw: string | null | undefined,
	fallback = '/watchlist'
): string {
	if (!raw) return fallback;
	const trimmed = raw.trim();
	if (
		!trimmed.startsWith('/') ||
		trimmed.startsWith('//') ||
		trimmed.startsWith('/login') ||
		trimmed.startsWith('/auth/')
	) {
		return fallback;
	}
	return trimmed;
}
