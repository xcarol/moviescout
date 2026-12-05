<script lang="ts">
	import { browser } from '$app/environment';
	import { replaceState } from '$app/navigation';
	import AdaptiveCardGrid from '$lib/components/core/AdaptiveCardGrid.svelte';
	import AppEmptyState from '$lib/components/core/AppEmptyState.svelte';
	import AppErrorView from '$lib/components/core/AppErrorView.svelte';
	import InfiniteScrollSentinel from '$lib/components/core/InfiniteScrollSentinel.svelte';
	import ListInfoBar, { type SelectOption } from '$lib/components/core/ListInfoBar.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import DiscoveryControlPanel from '$lib/components/discovery/DiscoveryControlPanel.svelte';
	import TitleCard from '$lib/components/titles/TitleCard.svelte';
	import {
		DEFAULT_DISCOVERY_OPTIONS,
		toDiscoverySearchParams
	} from '$lib/constants/discovery';
	import { t, tw } from '$lib/i18n';
	import type { DiscoveryOptions, TitleCardItem } from '$lib/types/tmdb';
	import { createTitleLightEnricher } from '$lib/utils/light-enrichment.svelte';
	import { loadListPrefs, saveListPrefs } from '$lib/utils/list-preferences';
	import { onMount, untrack } from 'svelte';
	import type { PageData } from './$types';

	type DiscoverSortKey = 'addedOrder' | 'alphabetically' | 'rating' | 'releaseDate' | 'runtime';

	const DISCOVER_LIST_NAME = 'discoverlist';
	const VALID_TYPES = ['', 'movie', 'tv', 'miniseries'] as const;
	const VALID_SORTS: readonly DiscoverSortKey[] = [
		'addedOrder',
		'alphabetically',
		'rating',
		'releaseDate',
		'runtime'
	];

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	const enricher = createTitleLightEnricher();

	let options = $state<DiscoveryOptions>(untrack(() => ({ ...data.options })));
	let enabledProviderIds = $state<number[]>(untrack(() => [...data.enabledProviderIds]));
	let items = $state<TitleCardItem[]>(untrack(() => [...data.batch.items]));
	let nextMoviePage = $state(untrack(() => data.batch.nextMoviePage));
	let nextTvPage = $state(untrack(() => data.batch.nextTvPage));
	let hasMore = $state(untrack(() => data.batch.hasMore));
	let showFilters = $state(false);
	let selectedType = $state('');
	let selectedSort = $state<DiscoverSortKey>('addedOrder');
	let sortAsc = $state(true);
	let loadingBatch = $state(false);
	let loadingMore = $state(false);
	let fetchError = $state(false);
	let activeRequestId = 0;

	$effect(() => {
		options = { ...data.options };
		enabledProviderIds = [...data.enabledProviderIds];
		items = [...data.batch.items];
		nextMoviePage = data.batch.nextMoviePage;
		nextTvPage = data.batch.nextTvPage;
		hasMore = data.batch.hasMore;
		fetchError = false;
	});

	onMount(() => {
		const saved = loadListPrefs<DiscoverSortKey>({
			listName: DISCOVER_LIST_NAME,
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

		if (!data.hasUrlParams) {
			syncUrlWithOptions(options);
		}
	});

	const anyFilterActive = $derived(
		options.theme !== 'any' ||
			options.mode !== 'forYou' ||
			options.epoch !== 'all' ||
			options.duration !== 'any' ||
			(options.filterByProviders && enabledProviderIds.length > 0)
	);

	const typeOptions = $derived<SelectOption[]>([
		{ value: '', label: t(data.locale, 'allTypes') },
		{ value: 'movie', label: t(data.locale, 'movies') },
		{ value: 'tv', label: t(data.locale, 'tvshows') },
		{ value: 'miniseries', label: t(data.locale, 'miniseries') }
	]);

	const sortOptions = $derived<SelectOption[]>([
		{ value: 'addedOrder', label: t(data.locale, 'sortAddedOrder') },
		{ value: 'alphabetically', label: t(data.locale, 'sortAlphabetically') },
		{ value: 'rating', label: t(data.locale, 'sortRating') },
		{ value: 'releaseDate', label: t(data.locale, 'sortReleaseDate') },
		{ value: 'runtime', label: t(data.locale, 'sortRuntime') }
	]);

	const displayedItems = $derived.by(() => {
		let filtered = items;
		if (selectedType === 'miniseries') {
			filtered = items.filter(
				(item) =>
					item.mediaType === 'tv' &&
					enricher.metaByKey[`tv_${item.id}`]?.type === 'Miniseries'
			);
		} else if (selectedType === 'movie' || selectedType === 'tv') {
			filtered = items.filter((item) => item.mediaType === selectedType);
		}

		if (selectedSort === 'addedOrder') {
			return sortAsc ? filtered : [...filtered].reverse();
		}

		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		const sorted = [...filtered].sort((a, b) => {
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

		return sorted;
	});

	$effect(() => {
		if (!browser) return;
		const targets =
			selectedType === 'miniseries' || selectedSort === 'runtime' ? items : displayedItems;
		if (targets.length > 0) {
			enricher.enqueue(targets, data.locale, data.region);
		}
	});

	function syncUrlWithOptions(nextOptions: DiscoveryOptions) {
		if (!browser) return;
		const params = toDiscoverySearchParams(nextOptions);
		const qs = params.toString();
		const target = qs ? `/discover?${qs}` : '/discover';
		if (`${window.location.pathname}${window.location.search}` !== target) {
			replaceState(target, {});
		}
	}

	async function persistDiscoverOptions(nextOptions: DiscoveryOptions) {
		try {
			await fetch('/api/preferences', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ discover: nextOptions })
			});
		} catch {
			// Ignore transient preference save failure.
		}
	}

	async function reloadFirstBatch(nextOptions: DiscoveryOptions) {
		const reqId = ++activeRequestId;
		loadingBatch = true;
		fetchError = false;

		try {
			const params = toDiscoverySearchParams(nextOptions);
			params.set('moviePage', '1');
			params.set('tvPage', '1');

			const response = await fetch(`/api/discover?${params.toString()}`);
			if (!response.ok) {
				throw new Error('Failed to load discovery');
			}
			const batch = (await response.json()) as {
				items: TitleCardItem[];
				nextMoviePage: number;
				nextTvPage: number;
				hasMore: boolean;
			};
			if (reqId !== activeRequestId) return;

			items = batch.items;
			nextMoviePage = batch.nextMoviePage;
			nextTvPage = batch.nextTvPage;
			hasMore = batch.hasMore;
		} catch {
			if (reqId === activeRequestId) {
				fetchError = true;
			}
		} finally {
			if (reqId === activeRequestId) {
				loadingBatch = false;
			}
		}
	}

	function handleOptionsChange(nextOptions: DiscoveryOptions) {
		options = nextOptions;
		syncUrlWithOptions(nextOptions);
		void persistDiscoverOptions(nextOptions);
		void reloadFirstBatch(nextOptions);
	}

	async function loadMore() {
		if (loadingMore || loadingBatch || !hasMore) return;
		const reqId = activeRequestId;
		loadingMore = true;

		try {
			const params = toDiscoverySearchParams(options);
			params.set('moviePage', String(nextMoviePage));
			params.set('tvPage', String(nextTvPage));
			if (items.length > 0) {
				params.set(
					'exclude',
					items
						.slice(-300)
						.map((it) => `${it.mediaType}_${it.id}`)
						.join(',')
				);
			}

			const response = await fetch(`/api/discover?${params.toString()}`);
			if (!response.ok || reqId !== activeRequestId) return;

			const batch = (await response.json()) as {
				items: TitleCardItem[];
				nextMoviePage: number;
				nextTvPage: number;
				hasMore: boolean;
			};
			if (reqId !== activeRequestId) return;

			const seen = new Set<string>(items.map((it) => `${it.mediaType}_${it.id}`));
			const appended = batch.items.filter((it) => !seen.has(`${it.mediaType}_${it.id}`));

			items = [...items, ...appended];
			nextMoviePage = batch.nextMoviePage;
			nextTvPage = batch.nextTvPage;
			hasMore = batch.hasMore && appended.length > 0;
		} catch {
			fetchError = true;
		} finally {
			if (reqId === activeRequestId) {
				loadingMore = false;
			}
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	jsonLd={data.seo.jsonLd}
/>

<section class="discover-page list-container" aria-labelledby="discover-heading">
	<h1 id="discover-heading" class="visually-hidden">{t(data.locale, 'discoverlistTitle')}</h1>

	<ListInfoBar
		locale={data.locale}
		count={displayedItems.length}
		{typeOptions}
		{selectedType}
		onTypeChange={(val) => {
			selectedType = val;
			saveListPrefs(DISCOVER_LIST_NAME, { selectedType: val });
		}}
		{sortOptions}
		{selectedSort}
		{sortAsc}
		onSortChange={(val) => {
			selectedSort = val as DiscoverSortKey;
			saveListPrefs(DISCOVER_LIST_NAME, { selectedSort: val });
		}}
		onToggleSortDirection={() => {
			sortAsc = !sortAsc;
			saveListPrefs(DISCOVER_LIST_NAME, { sortAsc });
		}}
		loading={loadingBatch}
		{showFilters}
		{anyFilterActive}
		onToggleFilters={() => {
			showFilters = !showFilters;
			saveListPrefs(DISCOVER_LIST_NAME, { showFilters });
		}}
	/>

	{#if showFilters}
		<DiscoveryControlPanel
			locale={data.locale}
			region={data.region}
			{options}
			{enabledProviderIds}
			{anyFilterActive}
			onOptionsChange={handleOptionsChange}
			onEnabledProvidersChange={(ids) => (enabledProviderIds = ids)}
		/>
	{/if}

	{#if fetchError && displayedItems.length === 0}
		<AppErrorView
			title={t(data.locale, 'errorMessageGeneric')}
			message={t(data.locale, 'networkErrorMessage')}
			retryLabel={tw(data.locale, 'retry')}
			onRetry={() => reloadFirstBatch(options)}
		/>
	{:else if displayedItems.length === 0 && !loadingBatch}
		<AppEmptyState
			title={t(data.locale, 'emptyDiscoveryTitle')}
			message={t(data.locale, 'emptyDiscoveryMessage')}
			actionLabel={anyFilterActive ? t(data.locale, 'discoveryResetFilters') : ''}
			onAction={anyFilterActive
				? () => handleOptionsChange({ ...DEFAULT_DISCOVERY_OPTIONS })
				: undefined}
		/>
	{:else}
		<AdaptiveCardGrid>
			{#each displayedItems as item (`${item.mediaType}_${item.id}`)}
				<TitleCard
					{item}
					locale={data.locale}
					light={enricher.metaByKey[`${item.mediaType}_${item.id}`] ?? null}
				/>
			{/each}
		</AdaptiveCardGrid>

		{#if fetchError}
			<AppErrorView
				title={t(data.locale, 'errorMessageGeneric')}
				message={t(data.locale, 'networkErrorMessage')}
				retryLabel={tw(data.locale, 'retry')}
				onRetry={() => {
					fetchError = false;
					void loadMore();
				}}
			/>
		{:else}
			<InfiniteScrollSentinel {hasMore} loading={loadingMore} onLoadMore={loadMore} />
		{/if}
	{/if}
</section>

<style>
	.discover-page {
		display: flex;
		flex-direction: column;
		padding-block-end: var(--space-xl);
	}
</style>
