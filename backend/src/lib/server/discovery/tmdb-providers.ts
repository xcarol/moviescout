import { TMDB_PROVIDERS_CACHE_TTL_MS } from '$lib/constants/app';
import type { SupportedLocale } from '$lib/i18n';
import type { RegionProvider } from '$lib/types/tmdb';
import { TtlLruCache } from '../core/cache';
import { fetchTmdbJson, toTmdbLanguage, type RawRecord } from '../core/tmdb-client';

const providersCache = new TtlLruCache<RegionProvider[]>({
	maxEntries: 250,
	defaultTtlMs: TMDB_PROVIDERS_CACHE_TTL_MS
});

export async function getRegionProviders(
	locale: SupportedLocale,
	region: string
): Promise<RegionProvider[]> {
	const cleanRegion = region.trim().toUpperCase();
	if (!cleanRegion) return [];

	const tmdbLang = toTmdbLanguage(locale);
	const cacheKey = `providers:${tmdbLang}:${cleanRegion}`;

	return providersCache.getOrFetch(cacheKey, async () => {
		const [movieRes, tvRes] = await Promise.all([
			fetchTmdbJson<RawRecord>('/watch/providers/movie', {
				language: tmdbLang,
				watch_region: cleanRegion
			}),
			fetchTmdbJson<RawRecord>('/watch/providers/tv', {
				language: tmdbLang,
				watch_region: cleanRegion
			})
		]);

		const byId = new Map<number, RegionProvider>();
		for (const source of [movieRes?.results, tvRes?.results]) {
			if (!Array.isArray(source)) continue;
			for (const raw of source) {
				if (!raw || typeof raw !== 'object') continue;
				const providerId = Number(raw.provider_id ?? 0);
				const providerName = String(raw.provider_name ?? '').trim();
				const logoPath = raw.logo_path ? String(raw.logo_path).trim() : '';
				if (!providerId || !providerName || !logoPath) continue;

				if (!byId.has(providerId)) {
					byId.set(providerId, {
						providerId,
						providerName,
						logoPath
					});
				}
			}
		}

		const collator = new Intl.Collator(locale, { sensitivity: 'base' });
		return Array.from(byId.values()).sort((a, b) =>
			collator.compare(a.providerName, b.providerName)
		);
	});
}

export function mergeRegionalProviders(
	globalIds: readonly number[],
	regionCatalogIds: readonly number[],
	enabledInRegionIds: readonly number[]
): number[] {
	const catalogSet = new Set<number>(regionCatalogIds);
	const preservedOtherRegions = globalIds.filter(
		(id) => Number.isSafeInteger(id) && id > 0 && !catalogSet.has(id)
	);
	const validEnabled = enabledInRegionIds.filter(
		(id) => Number.isSafeInteger(id) && id > 0
	);
	return Array.from(new Set<number>([...preservedOtherRegions, ...validEnabled]));
}

export function getActiveRegionProviderIds(
	globalIds: readonly number[],
	regionProviders: readonly RegionProvider[]
): number[] {
	if (globalIds.length === 0 || regionProviders.length === 0) return [];
	const globalSet = new Set<number>(globalIds);
	const active: number[] = [];
	for (const provider of regionProviders) {
		if (globalSet.has(provider.providerId)) {
			active.push(provider.providerId);
		}
	}
	return active;
}
