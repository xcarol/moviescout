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
	import PinnedTitleChip from '$lib/components/watchlist/PinnedTitleChip.svelte';
	import { PINNED_EXPANDED_STORAGE_KEY, WATCHLIST_NAME } from '$lib/constants/app';
	import { EMPTY_SEARCH_ASSET, EMPTY_WATCHLIST_ASSET } from '$lib/constants/urls';
	import { t, translateGenre, tw } from '$lib/i18n';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { TitleCardItem, TitleLightMeta } from '$lib/types/tmdb';
	import type { UserTitleEntry } from '$lib/types/user';
	import { createTitleLightEnricher } from '$lib/utils/light-enrichment.svelte';
	import { loadListPrefs, saveListPrefs } from '$lib/utils/list-preferences';
	import { normalizeForSearch } from '$lib/utils/text';
	import { onMount, untrack } from 'svelte';
	import type { PageData } from './$types';

	type WatchlistSortKey =
		| 'addedOrder'
		| 'alphabetically'
		| 'rating'
		| 'releaseDate'
		| 'runtime';

	const PAGE_BATCH_SIZE = 24;
	const VALID_TYPES = ['', 'movie', 'tv', 'miniseries'] as const;
	const VALID_SORTS: readonly WatchlistSortKey[] = [
		'alphabetically',
		'rating',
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
	let selectedSort = $state<WatchlistSortKey>('addedOrder');
	let sortAsc = $state(true);
	let selectedGenreIds = $state<number[]>([]);
	let excludeGenres = $state(false);
	let filterByProviders = $state(false);
	let localFilterText = $state('');
	let isPinnedExpanded = $state(true);
	let visibleLimit = $state(PAGE_BATCH_SIZE);
	let prefsLoaded = $state(false);
	let genresRequested = $state(false);

	$effect(() => {
		enabledProviderIds = [...data.enabledProviderIds];
	});

	onMount(() => {
		const saved = loadListPrefs<WatchlistSortKey>({
			listName: WATCHLIST_NAME,
			validTypes: VALID_TYPES,
			validSorts: VALID_SORTS,
			defaults: {
				showFilters: false,
				selectedType: '',
				selectedSort: 'addedOrder',
				sortAsc: true,
				selectedGenreIds: [],
				excludeGenres: false,
				filterByProviders: false,
				localFilterText: ''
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

		try {
			const rawPinned = localStorage.getItem(PINNED_EXPANDED_STORAGE_KEY);
			if (rawPinned === 'false') {
				isPinnedExpanded = false;
			}
		} catch {
			// Ignore storage access errors.
		}
		prefsLoaded = true;
	});

	function togglePinnedExpanded() {
		isPinnedExpanded = !isPinnedExpanded;
		if (browser) {
			try {
				localStorage.setItem(PINNED_EXPANDED_STORAGE_KEY, String(isPinnedExpanded));
			} catch {
				// Ignore storage access errors.
			}
		}
	}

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

	const allEntries = $derived(userLists.watchlistItems);
	const pinnedEntries = $derived(userLists.pinnedItems);
	const unpinnedEntries = $derived(allEntries.filter((entry) => !entry.isPinned));

	const localMatchedEntries = $derived.by(() => {
		return unpinnedEntries.filter((entry) => {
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
		for (const entry of unpinnedEntries) {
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
		{ value: 'releaseDate', label: t(data.locale, 'sortReleaseDate') },
		{ value: 'runtime', label: t(data.locale, 'sortRuntime') },
		{ value: 'addedOrder', label: t(data.locale, 'sortAddedOrder') }
	]);

	const anyFilterActive = $derived(
		selectedGenreIds.length > 0 ||
			(filterByProviders && enabledProviderIds.length > 0) ||
			localFilterText.trim().length > 0
	);

	const filteredCards = $derived.by<TitleCardItem[]>(() => {
		const localQuery = normalizeForSearch(localFilterText.trim());
		const activeProviders = filterByProviders && enabledProviderIds.length > 0;

		const matched: TitleCardItem[] = [];
		for (const entry of unpinnedEntries) {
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

			matched.push(card);
		}

		if (selectedSort === 'addedOrder') {
			return sortAsc ? matched : [...matched].reverse();
		}

		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		return [...matched].sort((a, b) => {
			let cmp = 0;
			if (selectedSort === 'alphabetically') {
				cmp = collator.compare(a.title, b.title);
			} else if (selectedSort === 'rating') {
				cmp = a.voteAverage - b.voteAverage;
			} else if (selectedSort === 'releaseDate') {
				cmp = a.releaseDate.localeCompare(b.releaseDate);
			} else if (selectedSort === 'runtime') {
				const lightA = enricher.metaByKey[`${a.mediaType}_${a.id}`];
				const lightB = enricher.metaByKey[`${b.mediaType}_${b.id}`];
				const runA =
					a.mediaType === 'movie'
						? (lightA?.runtime ?? 0)
						: (lightA?.numberOfEpisodes ?? 0);
				const runB =
					b.mediaType === 'movie'
						? (lightB?.runtime ?? 0)
						: (lightB?.numberOfEpisodes ?? 0);
				cmp = runA - runB;
			}
			if (cmp === 0) {
				cmp = collator.compare(a.title, b.title);
			}
			return sortAsc ? cmp : -cmp;
		});
	});

	const visibleCards = $derived(filteredCards.slice(0, visibleLimit));
	const hasMore = $derived(visibleLimit < filteredCards.length);

	$effect(() => {
		if (!browser || !prefsLoaded || allEntries.length === 0) return;
		const targets = [
			...pinnedEntries.map((entry) => ({ id: entry.tmdbId, mediaType: entry.mediaType })),
			...(needsFullEnrichment
				? localMatchedEntries.map((entry) => ({
						id: entry.tmdbId,
						mediaType: entry.mediaType
					}))
				: visibleCards.map((card) => ({ id: card.id, mediaType: card.mediaType })))
		];
		if (targets.length > 0) {
			enricher.enqueue(targets, data.locale, data.region);
		}
	});

	function loadMore() {
		if (visibleLimit < filteredCards.length) {
			visibleLimit = Math.min(filteredCards.length, visibleLimit + PAGE_BATCH_SIZE);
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

<section class="watchlist-page list-container" aria-labelledby="watchlist-heading">
	<h1 id="watchlist-heading" class="visually-hidden">{t(data.locale, 'watchlistTitle')}</h1>

	{#if !userLists.isLoggedIn}
		<div class="centered-empty">
			<AppEmptyState
				imageSrc={EMPTY_WATCHLIST_ASSET}
				title={t(data.locale, 'emptyWatchlistTitle')}
				message={t(data.locale, 'emptyWatchlistGuestMessage')}
				actionLabel={t(data.locale, 'messageEmptyLogin')}
				actionHref="/login?next=%2Fwatchlist"
			/>
		</div>
	{:else if allEntries.length === 0}
		<div class="centered-empty">
			<AppEmptyState
				imageSrc={EMPTY_WATCHLIST_ASSET}
				title={t(data.locale, 'emptyWatchlistTitle')}
				message={t(data.locale, 'emptyWatchlistMessage')}
				actionLabel={tw(data.locale, 'exploreCatalogCta')}
				actionHref="/discover"
			/>
		</div>
	{:else}
		<div class="list-sticky-bars">
			<div class="list-sticky-inner">
				<ListInfoBar
					locale={data.locale}
					count={filteredCards.length + pinnedEntries.length}
					{typeOptions}
					{selectedType}
					onTypeChange={(val) => {
						selectedType = val;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(WATCHLIST_NAME, { selectedType: val });
					}}
					{sortOptions}
					{selectedSort}
					{sortAsc}
					onSortChange={(val) => {
						selectedSort = val as WatchlistSortKey;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(WATCHLIST_NAME, { selectedSort: val });
					}}
					onToggleSortDirection={() => {
						sortAsc = !sortAsc;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(WATCHLIST_NAME, { sortAsc });
					}}
					loading={waitingForMeta || enricher.isLoading}
					{showFilters}
					{anyFilterActive}
					onToggleFilters={() => {
						showFilters = !showFilters;
						saveListPrefs(WATCHLIST_NAME, { showFilters });
					}}
				/>

				{#if showFilters}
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
							saveListPrefs(WATCHLIST_NAME, {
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
							saveListPrefs(WATCHLIST_NAME, { filterByProviders: active });
						}}
						{localFilterText}
						onLocalFilterTextChange={(txt) => {
							localFilterText = txt;
							visibleLimit = PAGE_BATCH_SIZE;
							saveListPrefs(WATCHLIST_NAME, { localFilterText: txt });
						}}
						onGenresOpen={() => (genresRequested = true)}
					/>
				{/if}
			</div>
		</div>

		{#if pinnedEntries.length > 0}
			<section class="pinned-section" aria-label={t(data.locale, 'watchingNow')}>
				<button
					type="button"
					class="pinned-toggle"
					aria-expanded={isPinnedExpanded}
					onclick={togglePinnedExpanded}
				>
					<span>{t(data.locale, 'watchingNow')}</span>
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="currentColor"
						aria-hidden="true"
					>
						{#if isPinnedExpanded}
							<path d="m7 14 5-5 5 5z" />
						{:else}
							<path d="m7 10 5 5 5-5z" />
						{/if}
					</svg>
				</button>

				{#if isPinnedExpanded}
					<div class="pinned-rail">
						{#each pinnedEntries as pinned (`${pinned.mediaType}_${pinned.tmdbId}`)}
							<PinnedTitleChip
								entry={pinned}
								locale={data.locale}
								light={enricher.metaByKey[`${pinned.mediaType}_${pinned.tmdbId}`] ?? null}
							/>
						{/each}
					</div>
				{/if}
			</section>
		{/if}

		{#if !prefsLoaded || waitingForMeta}
			<div class="centered-loading" role="status" aria-live="polite">
				<span class="list-spinner" aria-hidden="true"></span>
			</div>
		{:else if filteredCards.length === 0}
			{#if anyFilterActive || selectedType !== '' || pinnedEntries.length === 0}
				<AppEmptyState
					imageSrc={EMPTY_SEARCH_ASSET}
					title={t(data.locale, 'emptyDiscoveryTitle')}
					message={t(data.locale, 'emptyDiscoveryMessage')}
				/>
			{/if}
		{:else}
			<AdaptiveCardGrid>
				{#each visibleCards as item (`${item.mediaType}_${item.id}`)}
					<TitleCard
						{item}
						locale={data.locale}
						light={enricher.metaByKey[`${item.mediaType}_${item.id}`] ?? null}
					/>
				{/each}
			</AdaptiveCardGrid>

			<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
		{/if}
	{/if}
</section>

<style>
	.watchlist-page {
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

	.pinned-section {
		display: flex;
		flex-direction: column;
		border-block-end: 1px solid var(--color-border);
		padding-block-end: var(--space-sm);
	}

	.pinned-toggle {
		display: flex;
		align-items: center;
		justify-content: flex-start;
		gap: var(--space-xs);
		inline-size: 100%;
		padding: var(--space-sm) var(--space-md) var(--space-xs);
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		font-size: var(--text-title-sm);
		font-weight: 700;
		cursor: pointer;
	}

	.pinned-toggle:hover {
		color: var(--color-text);
	}

	.pinned-rail {
		display: flex;
		align-items: stretch;
		gap: var(--space-sm);
		padding-inline: var(--space-md);
		padding-block-start: var(--space-xxs);
		overflow-x: auto;
		scroll-snap-type: x proximity;
		scrollbar-width: thin;
	}
</style>
