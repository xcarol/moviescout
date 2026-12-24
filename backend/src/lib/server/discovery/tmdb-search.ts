import { TMDB_SEARCH_CACHE_TTL_MS } from '$lib/constants/app';
import type { SupportedLocale } from '$lib/i18n';
import type { CollectionCardItem, PersonSummary, SearchItem, TitleCardItem } from '$lib/types/tmdb';
import { normalizeForSearch } from '$lib/utils/text';
import { TtlLruCache } from '../core/cache';
import { fetchTmdbJson, toTitleSummary, toTmdbLanguage, type RawRecord } from '../core/tmdb-client';

const searchCache = new TtlLruCache<SearchItem[]>({
	maxEntries: 400,
	defaultTtlMs: TMDB_SEARCH_CACHE_TTL_MS
});

const MAX_RESULTS_PER_TYPE = 20;

interface RankedSearchItem {
	entry: SearchItem;
	score: number;
}

function computeRelevanceScore(
	name: string,
	normalizedQuery: string,
	indexInType: number,
	popularity: number
): number {
	const target = normalizeForSearch(name.trim());
	const query = normalizeForSearch(normalizedQuery);
	let bonus = 0;
	if (target === query) {
		bonus += 120;
	} else if (target.startsWith(query)) {
		bonus += 60;
	} else if (target.includes(query)) {
		bonus += 25;
	}
	const rankScore = Math.max(0, MAX_RESULTS_PER_TYPE - indexInType) * 2.5;
	const popScore = Math.log1p(Math.max(0, popularity)) * 6;
	return bonus + rankScore + popScore;
}

export async function searchAll(query: string, locale: SupportedLocale): Promise<SearchItem[]> {
	const trimmed = query.trim();
	if (!trimmed) return [];

	const tmdbLang = toTmdbLanguage(locale);
	const normalizedQuery = trimmed.toLowerCase();
	const cacheKey = `search:${tmdbLang}:${normalizedQuery}`;

	return searchCache.getOrFetch(cacheKey, async () => {
		const commonParams = {
			query: trimmed,
			page: '1',
			language: tmdbLang,
			include_adult: 'false'
		};

		const [moviesRes, tvRes, personsRes, collectionsRes] = await Promise.all([
			fetchTmdbJson<RawRecord>('/search/movie', commonParams),
			fetchTmdbJson<RawRecord>('/search/tv', commonParams),
			fetchTmdbJson<RawRecord>('/search/person', commonParams),
			fetchTmdbJson<RawRecord>('/search/collection', commonParams)
		]);

		const ranked: RankedSearchItem[] = [];

		if (Array.isArray(moviesRes?.results)) {
			const list = moviesRes.results.slice(0, MAX_RESULTS_PER_TYPE);
			for (let idx = 0; idx < list.length; idx++) {
				const raw = list[idx] as RawRecord;
				if (!raw || !raw.id) continue;
				const popularity = Number(raw.popularity ?? 0);
				const item: TitleCardItem = {
					...toTitleSummary(raw, 'movie'),
					popularity
				};
				ranked.push({
					entry: { kind: 'title', item },
					score: computeRelevanceScore(item.title, normalizedQuery, idx, popularity)
				});
			}
		}

		if (Array.isArray(tvRes?.results)) {
			const list = tvRes.results.slice(0, MAX_RESULTS_PER_TYPE);
			for (let idx = 0; idx < list.length; idx++) {
				const raw = list[idx] as RawRecord;
				if (!raw || !raw.id) continue;
				const popularity = Number(raw.popularity ?? 0);
				const item: TitleCardItem = {
					...toTitleSummary(raw, 'tv'),
					popularity
				};
				ranked.push({
					entry: { kind: 'title', item },
					score: computeRelevanceScore(item.title, normalizedQuery, idx, popularity)
				});
			}
		}

		if (Array.isArray(personsRes?.results)) {
			const list = personsRes.results.slice(0, MAX_RESULTS_PER_TYPE);
			for (let idx = 0; idx < list.length; idx++) {
				const raw = list[idx] as RawRecord;
				if (!raw || !raw.id) continue;
				const popularity = Number(raw.popularity ?? 0);
				const item: PersonSummary = {
					id: Number(raw.id),
					name: String(raw.name ?? ''),
					profilePath: raw.profile_path ? String(raw.profile_path) : null,
					role: '',
					department: raw.known_for_department
						? String(raw.known_for_department)
						: undefined
				};
				ranked.push({
					entry: { kind: 'person', item },
					score: computeRelevanceScore(item.name, normalizedQuery, idx, popularity)
				});
			}
		}

		if (Array.isArray(collectionsRes?.results)) {
			const list = collectionsRes.results.slice(0, MAX_RESULTS_PER_TYPE);
			for (let idx = 0; idx < list.length; idx++) {
				const raw = list[idx] as RawRecord;
				if (!raw || !raw.id) continue;
				const popularity = Number(raw.popularity ?? 0);
				const item: CollectionCardItem = {
					id: Number(raw.id),
					name: String(raw.name ?? ''),
					overview: String(raw.overview ?? ''),
					posterPath: raw.poster_path ? String(raw.poster_path) : null,
					backdropPath: raw.backdrop_path ? String(raw.backdrop_path) : null
				};
				ranked.push({
					entry: { kind: 'collection', item },
					score: computeRelevanceScore(item.name, normalizedQuery, idx, popularity)
				});
			}
		}

		ranked.sort((a, b) => b.score - a.score);
		return ranked.map((r) => r.entry);
	});
}
