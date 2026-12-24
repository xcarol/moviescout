import { browser } from '$app/environment';
import { SEARCH_HISTORY_STORAGE_KEY } from '$lib/constants/app';
import { normalizeForSearch } from './text';

const MAX_HISTORY_ITEMS = 40;

export function loadSearchHistory(): string[] {
	if (!browser) return [];
	try {
		const raw = localStorage.getItem(SEARCH_HISTORY_STORAGE_KEY);
		if (!raw) return [];
		const parsed = JSON.parse(raw);
		if (!Array.isArray(parsed)) return [];
		return parsed
			.filter((item): item is string => typeof item === 'string' && item.trim().length > 0)
			.slice(0, MAX_HISTORY_ITEMS);
	} catch {
		return [];
	}
}

function saveSearchHistory(items: string[]): void {
	if (!browser) return;
	try {
		if (items.length === 0) {
			localStorage.removeItem(SEARCH_HISTORY_STORAGE_KEY);
		} else {
			localStorage.setItem(SEARCH_HISTORY_STORAGE_KEY, JSON.stringify(items));
		}
	} catch {
		// Ignore storage quota or restricted-mode errors.
	}
}

export function addSearchHistoryTerm(current: readonly string[], term: string): string[] {
	const clean = term.trim();
	if (!clean) return [...current];
	const cleanLower = clean.toLowerCase();

	const filtered = current.filter((item) => {
		const lower = item.toLowerCase();
		return lower !== cleanLower && !cleanLower.startsWith(lower);
	});

	const next = [clean, ...filtered].slice(0, MAX_HISTORY_ITEMS);
	saveSearchHistory(next);
	return next;
}

export function removeSearchHistoryTerm(current: readonly string[], term: string): string[] {
	const cleanLower = term.trim().toLowerCase();
	const next = current.filter((item) => item.trim().toLowerCase() !== cleanLower);
	saveSearchHistory(next);
	return next;
}

export function clearSearchHistory(): string[] {
	saveSearchHistory([]);
	return [];
}

export function getSearchSuggestions(
	history: readonly string[],
	query: string,
	limit = 5
): string[] {
	const trimmed = normalizeForSearch(query.trim());
	if (!trimmed) {
		return history.slice(0, limit);
	}
	return history
		.filter((item) => {
			const normalized = normalizeForSearch(item);
			return normalized !== trimmed && normalized.startsWith(trimmed);
		})
		.slice(0, limit);
}
