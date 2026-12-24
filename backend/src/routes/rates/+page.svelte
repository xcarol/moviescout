<script lang="ts">
	import { browser } from '$app/environment';
	import AdaptiveCardGrid from '$lib/components/core/AdaptiveCardGrid.svelte';
	import AppEmptyState from '$lib/components/core/AppEmptyState.svelte';
	import type { GenreOption } from '$lib/components/core/GenresDialog.svelte';
	import InfiniteScrollSentinel from '$lib/components/core/InfiniteScrollSentinel.svelte';
	import ListFilterPanel from '$lib/components/core/ListFilterPanel.svelte';
	import ListInfoBar, { type SelectOption } from '$lib/components/core/ListInfoBar.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TitleCard from '$lib/components/titles/TitleCard.svelte';
	import RatingFilterTabs from '$lib/components/watchlist/RatingFilterTabs.svelte';
	import { RATESLIST_NAME, SEEN_RATING } from '$lib/constants/app';
	import { EMPTY_RATES_ASSET, EMPTY_SEARCH_ASSET } from '$lib/constants/urls';
	import { t, translateGenre } from '$lib/i18n';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { TitleCardItem, TitleLightMeta } from '$lib/types/tmdb';
	import type { RatingFilterMode, UserTitleEntry } from '$lib/types/user';
	import { createTitleLightEnricher } from '$lib/utils/light-enrichment.svelte';
	import { loadListPrefs, saveListPrefs } from '$lib/utils/list-preferences';
	import { normalizeForSearch } from '$lib/utils/text';
	import { onMount, untrack } from 'svelte';
	import type { PageData } from './$types';

	type RatesSortKey =
		| 'alphabetically'
		| 'rating'
		| 'userRating'
		| 'dateRated'
		| 'releaseDate'
		| 'runtime'
		| 'addedOrder';

	const PAGE_BATCH_SIZE = 24;
	const VALID_TYPES = ['', 'movie', 'tv', 'miniseries'] as const;
	const VALID_SORTS: readonly RatesSortKey[] = [
		'alphabetically',
		'rating',
		'userRating',
		'dateRated',
		'releaseDate',
		'runtime',
		'addedOrder'
	];

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	const enricher = createTitleLightEnricher();

	let enabledProviderIds = $state<number[]>(untrack(() => [...data.enabledProviderIds]));
	let showFilters = $state(false);
	let selectedType = $state('');
	let selectedSort = $state<RatesSortKey>('dateRated');
	let sortAsc = $state(false);
	let selectedGenreIds = $state<number[]>([]);
	let excludeGenres = $state(false);
	let filterByProviders = $state(false);
	let localFilterText = $state('');
	let ratingFilter = $state<RatingFilterMode>('rated');
	let visibleLimit = $state(PAGE_BATCH_SIZE);
	let prefsLoaded = $state(false);
	let genresRequested = $state(false);

	$effect(() => {
		enabledProviderIds = [...data.enabledProviderIds];
	});

	onMount(() => {
		const saved = loadListPrefs<RatesSortKey>({
			listName: RATESLIST_NAME,
			validTypes: VALID_TYPES,
			validSorts: VALID_SORTS,
			defaults: {
				showFilters: false,
				selectedType: '',
				selectedSort: 'dateRated',
				sortAsc: false,
				selectedGenreIds: [],
				excludeGenres: false,
				filterByProviders: false,
				localFilterText: '',
				ratingFilter: 'rated'
			}
		});
		showFilters = saved.showFilters;
		selectedType = saved.selectedType;
		selectedSort = saved.selectedSort;
		sortAsc = saved.sortAsc;
		selectedGenreIds = saved.selectedGenreIds;
		excludeGenres = saved.excludeGenres;
		filterByProviders = saved.filterByProviders;
		localFilterText = saved.localFilterText;
		ratingFilter = saved.ratingFilter ?? 'rated';
		prefsLoaded = true;
	});

	function toCardItem(entry: UserTitleEntry, light?: TitleLightMeta | null): TitleCardItem {
		const title = light?.title || entry.name;
		return {
			id: entry.tmdbId,
			mediaType: entry.mediaType,
			title,
			originalTitle: title,
			posterPath: light?.posterPath ?? entry.posterPath,
			backdropPath: null,
			releaseDate: light?.releaseDate ?? '',
			voteAverage: light && light.voteAverage > 0 ? light.voteAverage : entry.voteAverage,
			voteCount: 0,
			overview: '',
			genreIds: light?.genreIds ?? []
		};
	}

	const allEntries = $derived(userLists.ratesItems);

	const localMatchedEntries = $derived.by(() => {
		return allEntries.filter((entry) => {
			if (ratingFilter === 'rated' && !(entry.rating > SEEN_RATING)) return false;
			if (ratingFilter === 'seen' && entry.rating !== SEEN_RATING) return false;
			if (ratingFilter === 'following' && !entry.notifyNewSeasons) return false;
			if (selectedType === 'movie') return entry.mediaType === 'movie';
			if (selectedType === 'tv' || selectedType === 'miniseries') {
				return entry.mediaType === 'tv';
			}
			return true;
		});
	});

	const needsStrictMetaWait = $derived(
		selectedType === 'miniseries' ||
			selectedGenreIds.length > 0 ||
			(filterByProviders && enabledProviderIds.length > 0) ||
			selectedSort === 'releaseDate' ||
			selectedSort === 'runtime'
	);

	const needsFullEnrichment = $derived(
		genresRequested || needsStrictMetaWait || localFilterText.trim().length > 0
	);

	const waitingForMeta = $derived(
		needsStrictMetaWait &&
			localMatchedEntries.some((entry) => !enricher.isSettled(entry.mediaType, entry.tmdbId))
	);

	const availableGenres = $derived.by<GenreOption[]>(() => {
		const ids = new Set<number>();
		for (const entry of allEntries) {
			const light = enricher.metaByKey[`${entry.mediaType}_${entry.tmdbId}`];
			if (light) {
				for (const gid of light.genreIds) {
					ids.add(gid);
				}
			}
		}
		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		const opts: GenreOption[] = [];
		for (const id of ids) {
			const name = translateGenre(id, data.locale);
			if (name) opts.push({ id, name });
		}
		return opts.sort((a, b) => collator.compare(a.name, b.name));
	});

	const typeOptions = $derived<SelectOption[]>([
		{ value: '', label: t(data.locale, 'allTypes') },
		{ value: 'movie', label: t(data.locale, 'movies') },
		{ value: 'tv', label: t(data.locale, 'tvshows') },
		{ value: 'miniseries', label: t(data.locale, 'miniseries') }
	]);

	const sortOptions = $derived<SelectOption[]>([
		{ value: 'alphabetically', label: t(data.locale, 'sortAlphabetically') },
		{ value: 'rating', label: t(data.locale, 'sortRating') },
		{ value: 'userRating', label: t(data.locale, 'sortUserRating') },
		{ value: 'dateRated', label: t(data.locale, 'sortDateRated') },
		{ value: 'releaseDate', label: t(data.locale, 'sortReleaseDate') },
		{ value: 'runtime', label: t(data.locale, 'sortRuntime') },
		{ value: 'addedOrder', label: t(data.locale, 'sortAddedOrder') }
	]);

	const anyFilterActive = $derived(
		selectedGenreIds.length > 0 ||
			(filterByProviders && enabledProviderIds.length > 0) ||
			localFilterText.trim().length > 0 ||
			ratingFilter === 'seen' ||
			ratingFilter === 'following'
	);

	const filteredPairs = $derived.by<Array<{ entry: UserTitleEntry; card: TitleCardItem }>>(() => {
		const localQuery = normalizeForSearch(localFilterText.trim());
		const activeProviders = filterByProviders && enabledProviderIds.length > 0;

		const matched: Array<{ entry: UserTitleEntry; card: TitleCardItem }> = [];
		for (const entry of allEntries) {
			if (ratingFilter === 'rated' && !(entry.rating > SEEN_RATING)) continue;
			if (ratingFilter === 'seen' && entry.rating !== SEEN_RATING) continue;
			if (ratingFilter === 'following' && !entry.notifyNewSeasons) continue;

			const light = enricher.metaByKey[`${entry.mediaType}_${entry.tmdbId}`] ?? null;
			const card = toCardItem(entry, light);

			if (selectedType === 'miniseries') {
				if (entry.mediaType !== 'tv' || light?.type !== 'Miniseries') continue;
			} else if (selectedType === 'movie' || selectedType === 'tv') {
				if (entry.mediaType !== selectedType) continue;
			}

			if (localQuery) {
				const matchesTitle =
					normalizeForSearch(card.title).includes(localQuery) ||
					normalizeForSearch(entry.name).includes(localQuery);
				if (!matchesTitle) continue;
			}

			if (selectedGenreIds.length > 0) {
				const hasAny = card.genreIds.some((gid) => selectedGenreIds.includes(gid));
				if (excludeGenres ? hasAny : !hasAny) continue;
			}

			if (activeProviders) {
				if (!light || !light.providerIds.some((pid) => enabledProviderIds.includes(pid))) {
					continue;
				}
			}

			matched.push({ entry, card });
		}

		if (selectedSort === 'addedOrder') {
			return sortAsc ? matched : [...matched].reverse();
		}

		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		return [...matched].sort((a, b) => {
			let cmp = 0;
			if (selectedSort === 'alphabetically') {
				cmp = collator.compare(a.card.title, b.card.title);
			} else if (selectedSort === 'rating') {
				cmp = a.card.voteAverage - b.card.voteAverage;
			} else if (selectedSort === 'userRating') {
				cmp = a.entry.rating - b.entry.rating;
			} else if (selectedSort === 'dateRated') {
				cmp = a.entry.ratedDate.localeCompare(b.entry.ratedDate);
			} else if (selectedSort === 'releaseDate') {
				cmp = a.card.releaseDate.localeCompare(b.card.releaseDate);
			} else if (selectedSort === 'runtime') {
				const lightA = enricher.metaByKey[`${a.card.mediaType}_${a.card.id}`];
				const lightB = enricher.metaByKey[`${b.card.mediaType}_${b.card.id}`];
				const runA =
					a.card.mediaType === 'movie'
						? (lightA?.runtime ?? 0)
						: (lightA?.numberOfEpisodes ?? 0);
				const runB =
					b.card.mediaType === 'movie'
						? (lightB?.runtime ?? 0)
						: (lightB?.numberOfEpisodes ?? 0);
				cmp = runA - runB;
			}
			if (cmp === 0) {
				cmp = collator.compare(a.card.title, b.card.title);
			}
			return sortAsc ? cmp : -cmp;
		});
	});

	const visiblePairs = $derived(filteredPairs.slice(0, visibleLimit));
	const hasMore = $derived(visibleLimit < filteredPairs.length);

	$effect(() => {
		if (!browser || !prefsLoaded || allEntries.length === 0) return;
		const targets = needsFullEnrichment
			? localMatchedEntries.map((entry) => ({ id: entry.tmdbId, mediaType: entry.mediaType }))
			: visiblePairs.map(({ card }) => ({ id: card.id, mediaType: card.mediaType }));
		if (targets.length > 0) {
			enricher.enqueue(targets, data.locale, data.region);
		}
	});

	function loadMore() {
		if (visibleLimit < filteredPairs.length) {
			visibleLimit = Math.min(filteredPairs.length, visibleLimit + PAGE_BATCH_SIZE);
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<section class="rates-page list-container" aria-labelledby="rates-heading">
	<h1 id="rates-heading" class="visually-hidden">{t(data.locale, 'rateslistTitle')}</h1>

	{#if !userLists.isLoggedIn}
		<div class="centered-empty">
			<AppEmptyState
				imageSrc={EMPTY_RATES_ASSET}
				title={t(data.locale, 'emptyRates')}
				message={t(data.locale, 'emptyRatesMessage')}
				actionLabel={t(data.locale, 'messageEmptyLogin')}
				actionHref="/login?next=%2Frates"
			/>
		</div>
	{:else if allEntries.length === 0}
		<div class="centered-empty">
			<AppEmptyState
				imageSrc={EMPTY_RATES_ASSET}
				title={t(data.locale, 'emptyRates')}
				message={t(data.locale, 'emptyRatesMessage')}
			/>
		</div>
	{:else}
		<div class="list-sticky-bars">
			<div class="list-sticky-inner">
				<ListInfoBar
					locale={data.locale}
					count={filteredPairs.length}
					{typeOptions}
					{selectedType}
					onTypeChange={(val) => {
						selectedType = val;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(RATESLIST_NAME, { selectedType: val });
					}}
					{sortOptions}
					{selectedSort}
					{sortAsc}
					onSortChange={(val) => {
						selectedSort = val as RatesSortKey;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(RATESLIST_NAME, { selectedSort: val });
					}}
					onToggleSortDirection={() => {
						sortAsc = !sortAsc;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(RATESLIST_NAME, { sortAsc });
					}}
					loading={waitingForMeta || enricher.isLoading}
					{showFilters}
					{anyFilterActive}
					onToggleFilters={() => {
						showFilters = !showFilters;
						saveListPrefs(RATESLIST_NAME, { showFilters });
					}}
				/>

				{#if showFilters}
					{#snippet ratingTabsRow()}
						<RatingFilterTabs
							locale={data.locale}
							value={ratingFilter}
							onChange={(nextMode) => {
								ratingFilter = nextMode;
								visibleLimit = PAGE_BATCH_SIZE;
								saveListPrefs(RATESLIST_NAME, { ratingFilter: nextMode });
							}}
						/>
					{/snippet}

					<ListFilterPanel
						locale={data.locale}
						region={data.region}
						genres={availableGenres}
						{selectedGenreIds}
						{excludeGenres}
						onGenresChange={(gIds, excl) => {
							selectedGenreIds = gIds;
							excludeGenres = excl;
							visibleLimit = PAGE_BATCH_SIZE;
							saveListPrefs(RATESLIST_NAME, {
								selectedGenreIds: gIds,
								excludeGenres: excl
							});
						}}
						{enabledProviderIds}
						{filterByProviders}
						onEnabledProvidersChange={(ids) => (enabledProviderIds = ids)}
						onFilterByProvidersChange={(active) => {
							filterByProviders = active;
							visibleLimit = PAGE_BATCH_SIZE;
							saveListPrefs(RATESLIST_NAME, { filterByProviders: active });
						}}
						{localFilterText}
						onLocalFilterTextChange={(txt) => {
							localFilterText = txt;
							visibleLimit = PAGE_BATCH_SIZE;
							saveListPrefs(RATESLIST_NAME, { localFilterText: txt });
						}}
						onGenresOpen={() => (genresRequested = true)}
						bottom={ratingTabsRow}
					/>
				{/if}
			</div>
		</div>

		{#if !prefsLoaded || waitingForMeta}
			<div class="centered-loading" role="status" aria-live="polite">
				<span class="list-spinner" aria-hidden="true"></span>
			</div>
		{:else if filteredPairs.length === 0}
			<AppEmptyState
				imageSrc={EMPTY_SEARCH_ASSET}
				title={t(data.locale, 'emptyDiscoveryTitle')}
				message={t(data.locale, 'emptyDiscoveryMessage')}
			/>
		{:else}
			<AdaptiveCardGrid>
				{#each visiblePairs as { card } (`${card.mediaType}_${card.id}`)}
					<TitleCard
						item={card}
						locale={data.locale}
						light={enricher.metaByKey[`${card.mediaType}_${card.id}`] ?? null}
					/>
				{/each}
			</AdaptiveCardGrid>

			<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
		{/if}
	{/if}
</section>

<style>
	.rates-page {
		display: flex;
		flex-direction: column;
		min-block-size: calc(100dvh - var(--site-header-height) - 24px);
		padding-block-end: var(--space-xl);
		overflow-anchor: none;
	}

	.centered-empty {
		display: flex;
		flex: 1 1 auto;
		align-items: center;
		justify-content: center;
	}

	.centered-loading {
		display: flex;
		flex: 1 1 auto;
		align-items: center;
		justify-content: center;
		padding-block: var(--space-xxl);
	}

	.list-spinner {
		inline-size: 28px;
		block-size: 28px;
		border-radius: var(--radius-full);
		border: 3px solid var(--color-outline);
		border-block-start-color: var(--color-primary);
		animation: list-spin 700ms linear infinite;
	}

	@keyframes list-spin {
		to {
			transform: rotate(360deg);
		}
	}
</style>
