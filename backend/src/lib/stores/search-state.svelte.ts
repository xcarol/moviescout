import { browser } from '$app/environment';

const LAST_SEARCH_QUERY_KEY = 'ms_last_search_query';

let lastQuery = $state('');
let hasMutated = false;

export const searchState = {
	get query() {
		return lastQuery;
	},
	get href() {
		return lastQuery ? `/search?q=${encodeURIComponent(lastQuery)}` : '/search';
	}
};

export function hydrateLastSearchQuery(): void {
	if (!browser || hasMutated) return;
	try {
		lastQuery = sessionStorage.getItem(LAST_SEARCH_QUERY_KEY)?.trim() ?? '';
	} catch {
		// Ignore sessionStorage access errors.
	}
}

export function setLastSearchQuery(rawQuery: string): void {
	const clean = rawQuery.trim();
	hasMutated = true;
	lastQuery = clean;
	if (!browser) return;
	try {
		if (clean) {
			sessionStorage.setItem(LAST_SEARCH_QUERY_KEY, clean);
		} else {
			sessionStorage.removeItem(LAST_SEARCH_QUERY_KEY);
		}
	} catch {
		// Ignore sessionStorage access errors.
	}
}
