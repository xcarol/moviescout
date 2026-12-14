import { browser } from '$app/environment';
import { LIST_PREFS_STORAGE_PREFIX } from '$lib/constants/app';
import type { RatingFilterMode } from '$lib/types/user';

const VALID_RATING_FILTERS: readonly RatingFilterMode[] = ['all', 'rated', 'seen', 'following'];

export interface StoredListPrefs {
	showFilters?: boolean;
	selectedType?: string;
	selectedSort?: string;
	sortAsc?: boolean;
	selectedGenreIds?: number[];
	excludeGenres?: boolean;
	filterByProviders?: boolean;
	localFilterText?: string;
	ratingFilter?: RatingFilterMode;
}

export interface ResolvedListPrefs<S extends string> {
	showFilters: boolean;
	selectedType: string;
	selectedSort: S;
	sortAsc: boolean;
	selectedGenreIds: number[];
	excludeGenres: boolean;
	filterByProviders: boolean;
	localFilterText: string;
	ratingFilter?: RatingFilterMode;
}

function storageKey(listName: string): string {
	return `${LIST_PREFS_STORAGE_PREFIX}:${listName}`;
}

export function readRawListPrefs(listName: string): StoredListPrefs {
	if (!browser) return {};
	try {
		const raw = localStorage.getItem(storageKey(listName));
		if (!raw) return {};
		const parsed = JSON.parse(raw);
		return parsed && typeof parsed === 'object' ? (parsed as StoredListPrefs) : {};
	} catch {
		return {};
	}
}

export function loadListPrefs<S extends string>(options: {
	listName: string;
	validTypes: readonly string[];
	validSorts: readonly S[];
	defaults: ResolvedListPrefs<S>;
}): ResolvedListPrefs<S> {
	const { listName, validTypes, validSorts, defaults } = options;
	const raw = readRawListPrefs(listName);

	const selectedType =
		typeof raw.selectedType === 'string' && validTypes.includes(raw.selectedType)
			? raw.selectedType
			: defaults.selectedType;

	const selectedSort =
		typeof raw.selectedSort === 'string' && (validSorts as readonly string[]).includes(raw.selectedSort)
			? (raw.selectedSort as S)
			: defaults.selectedSort;

	const selectedGenreIds = Array.isArray(raw.selectedGenreIds)
		? Array.from(
				new Set(
					raw.selectedGenreIds
						.map((v) => Number(v))
						.filter((id) => Number.isSafeInteger(id) && id > 0)
				)
			)
		: defaults.selectedGenreIds;

	const ratingFilter =
		typeof raw.ratingFilter === 'string' &&
		(VALID_RATING_FILTERS as readonly string[]).includes(raw.ratingFilter)
			? (raw.ratingFilter as RatingFilterMode)
			: defaults.ratingFilter;

	return {
		showFilters: typeof raw.showFilters === 'boolean' ? raw.showFilters : defaults.showFilters,
		selectedType,
		selectedSort,
		sortAsc: typeof raw.sortAsc === 'boolean' ? raw.sortAsc : defaults.sortAsc,
		selectedGenreIds,
		excludeGenres:
			typeof raw.excludeGenres === 'boolean' ? raw.excludeGenres : defaults.excludeGenres,
		filterByProviders:
			typeof raw.filterByProviders === 'boolean'
				? raw.filterByProviders
				: defaults.filterByProviders,
		localFilterText:
			typeof raw.localFilterText === 'string' ? raw.localFilterText : defaults.localFilterText,
		ratingFilter
	};
}

export function saveListPrefs(listName: string, patch: Partial<StoredListPrefs>): void {
	if (!browser) return;
	try {
		const current = readRawListPrefs(listName);
		const next: StoredListPrefs = { ...current, ...patch };
		localStorage.setItem(storageKey(listName), JSON.stringify(next));
	} catch {
		// Ignore storage quota or private-mode errors.
	}
}
