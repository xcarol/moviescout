<script lang="ts">
	import { browser } from '$app/environment';
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import AdaptiveCardGrid from '$lib/components/core/AdaptiveCardGrid.svelte';
	import AppEmptyState from '$lib/components/core/AppEmptyState.svelte';
	import AppErrorView from '$lib/components/core/AppErrorView.svelte';
	import type { GenreOption } from '$lib/components/core/GenresDialog.svelte';
	import InfiniteScrollSentinel from '$lib/components/core/InfiniteScrollSentinel.svelte';
	import ListFilterPanel from '$lib/components/core/ListFilterPanel.svelte';
	import ListInfoBar, { type SelectOption } from '$lib/components/core/ListInfoBar.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import CollectionCard from '$lib/components/discovery/CollectionCard.svelte';
	import PersonCard from '$lib/components/people/PersonCard.svelte';
	import TitleCard from '$lib/components/titles/TitleCard.svelte';
	import { t, translateDepartment, translateGenre, tw } from '$lib/i18n';
	import { setLastSearchQuery } from '$lib/stores/search-state.svelte';
	import type { SearchItem, TitleCardItem } from '$lib/types/tmdb';
	import { createTitleLightEnricher } from '$lib/utils/light-enrichment.svelte';
	import { loadListPrefs, saveListPrefs } from '$lib/utils/list-preferences';
	import { normalizeForSearch } from '$lib/utils/text';
	import {
		addSearchHistoryTerm,
		clearSearchHistory,
		getSearchSuggestions,
		loadSearchHistory,
		removeSearchHistoryTerm
	} from '$lib/utils/search-history';
	import { onDestroy, onMount, untrack } from 'svelte';
	import type { PageData, Snapshot } from './$types';

	interface SearchSnapshot {
		query: string;
		visibleLimit: number;
	}

	type SearchSortKey = 'relevance' | 'alphabetically' | 'rating' | 'releaseDate' | 'runtime';

	const PAGE_BATCH_SIZE = 24;
	const SEARCH_LIST_NAME = 'searchlist';
	const VALID_TYPES = ['', 'movie', 'tv', 'person', 'collection'] as const;
	const VALID_SORTS: readonly SearchSortKey[] = [
		'relevance',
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
	const searchInputId = $props.id();

	let inputText = $state(untrack(() => data.query));
	let activeQuery = $state(untrack(() => data.query));
	let results = $state<SearchItem[]>(untrack(() => [...data.items]));
	let enabledProviderIds = $state<number[]>(untrack(() => [...data.enabledProviderIds]));
	let history = $state<string[]>([]);
	let isInputFocused = $state(false);
	let loading = $state(false);
	let fetchError = $state(untrack(() => Boolean(data.loadError)));

	let selectedType = $state('');
	let selectedSort = $state<SearchSortKey>('relevance');
	let sortAsc = $state(true);
	let showFilters = $state(false);
	let selectedGenreIds = $state<number[]>([]);
	let excludeGenres = $state(false);
	let filterByProviders = $state(false);
	let localFilterText = $state('');
	let visibleLimit = $state(PAGE_BATCH_SIZE);

	let debounceTimer: ReturnType<typeof setTimeout> | null = null;
	let requestSeq = 0;

	export const snapshot: Snapshot<SearchSnapshot> = {
		capture: () => ({
			query: activeQuery,
			visibleLimit
		}),
		restore: (snap) => {
			if (snap && snap.query === data.query && snap.visibleLimit > PAGE_BATCH_SIZE) {
				visibleLimit = snap.visibleLimit;
			}
		}
	};

	$effect(() => {
		activeQuery = data.query;
		results = [...data.items];
		enabledProviderIds = [...data.enabledProviderIds];
		fetchError = Boolean(data.loadError);
		visibleLimit = PAGE_BATCH_SIZE;
		setLastSearchQuery(data.query);
		if (!isInputFocused || data.query === '') {
			inputText = data.query;
		}
	});

	onMount(() => {
		const saved = loadListPrefs<SearchSortKey>({
			listName: SEARCH_LIST_NAME,
			validTypes: VALID_TYPES,
			validSorts: VALID_SORTS,
			defaults: {
				showFilters: false,
				selectedType: '',
				selectedSort: 'relevance',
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

		history = loadSearchHistory();
		if (activeQuery) {
			history = addSearchHistoryTerm(history, activeQuery);
		}
	});

	onDestroy(() => {
		if (debounceTimer) clearTimeout(debounceTimer);
	});

	const suggestions = $derived(getSearchSuggestions(history, inputText, 5));
	const showSuggestionsDropdown = $derived(
		isInputFocused && inputText.trim().length > 0 && suggestions.length > 0
	);

	const availableGenres = $derived.by<GenreOption[]>(() => {
		const ids = new Set<number>();
		for (const entry of results) {
			if (entry.kind === 'title') {
				for (const gid of entry.item.genreIds) {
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
		{ value: '', label: t(data.locale, 'results') },
		{ value: 'movie', label: t(data.locale, 'movies') },
		{ value: 'tv', label: t(data.locale, 'tvshows') },
		{ value: 'person', label: t(data.locale, 'cast') },
		{ value: 'collection', label: t(data.locale, 'collection') }
	]);

	const sortOptions = $derived<SelectOption[]>([
		{ value: 'relevance', label: t(data.locale, 'sortRelevance') },
		{ value: 'alphabetically', label: t(data.locale, 'sortAlphabetically') },
		{ value: 'rating', label: t(data.locale, 'sortRating') },
		{ value: 'releaseDate', label: t(data.locale, 'sortReleaseDate') },
		{ value: 'runtime', label: t(data.locale, 'sortRuntime') }
	]);

	const anyFilterActive = $derived(
		selectedGenreIds.length > 0 ||
			(filterByProviders && enabledProviderIds.length > 0) ||
			localFilterText.trim().length > 0
	);

	function getEntryName(entry: SearchItem): string {
		return entry.kind === 'title' ? entry.item.title : entry.item.name;
	}

	const filteredResults = $derived.by(() => {
		const localQuery = normalizeForSearch(localFilterText.trim());
		const activeProviders = filterByProviders && enabledProviderIds.length > 0;

		let list = results.filter((entry) => {
			if (selectedType === 'movie') {
				if (entry.kind !== 'title' || entry.item.mediaType !== 'movie') return false;
			} else if (selectedType === 'tv') {
				if (entry.kind !== 'title' || entry.item.mediaType !== 'tv') return false;
			} else if (selectedType === 'person') {
				if (entry.kind !== 'person') return false;
			} else if (selectedType === 'collection') {
				if (entry.kind !== 'collection') return false;
			}

			if (localQuery) {
				const name = normalizeForSearch(getEntryName(entry));
				let matchesLocal = name.includes(localQuery);
				if (!matchesLocal && entry.kind === 'person' && entry.item.department) {
					matchesLocal = normalizeForSearch(
						translateDepartment(entry.item.department, data.locale)
					).includes(localQuery);
				}
				if (!matchesLocal) return false;
			}

			if (selectedGenreIds.length > 0) {
				if (entry.kind !== 'title') return false;
				const hasAny = entry.item.genreIds.some((id) => selectedGenreIds.includes(id));
				if (excludeGenres ? hasAny : !hasAny) return false;
			}

			if (activeProviders) {
				if (entry.kind !== 'title') return false;
				const light = enricher.metaByKey[`${entry.item.mediaType}_${entry.item.id}`];
				if (!light) return false;
				if (!light.providerIds.some((id) => enabledProviderIds.includes(id))) {
					return false;
				}
			}

			return true;
		});

		if (selectedSort === 'relevance') {
			return sortAsc ? list : [...list].reverse();
		}

		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		const queryLower = normalizeForSearch(activeQuery.trim());

		const sorted = [...list].sort((a, b) => {
			let cmp = 0;
			if (selectedSort === 'rating') {
				const valA = a.kind === 'title' ? a.item.voteAverage : 0;
				const valB = b.kind === 'title' ? b.item.voteAverage : 0;
				cmp = valA - valB;
			} else if (selectedSort === 'releaseDate') {
				const valA = a.kind === 'title' ? a.item.releaseDate : '';
				const valB = b.kind === 'title' ? b.item.releaseDate : '';
				cmp = valA.localeCompare(valB);
			} else if (selectedSort === 'runtime') {
				const getRun = (entry: SearchItem) => {
					if (entry.kind !== 'title') return 0;
					const light = enricher.metaByKey[`${entry.item.mediaType}_${entry.item.id}`];
					return entry.item.mediaType === 'movie'
						? (light?.runtime ?? 0)
						: (light?.numberOfEpisodes ?? 0);
				};
				cmp = getRun(a) - getRun(b);
			}

			const nameA = getEntryName(a);
			const nameB = getEntryName(b);

			if (cmp === 0) {
				if (selectedSort !== 'alphabetically' && queryLower) {
					const lowerA = normalizeForSearch(nameA);
					const lowerB = normalizeForSearch(nameB);
					if (lowerA === queryLower && lowerB !== queryLower) return sortAsc ? -1 : 1;
					if (lowerA !== queryLower && lowerB === queryLower) return sortAsc ? 1 : -1;
				}
				cmp = collator.compare(nameA, nameB);
			}

			return sortAsc ? cmp : -cmp;
		});

		return sorted;
	});

	const visibleResults = $derived(filteredResults.slice(0, visibleLimit));
	const hasMore = $derived(visibleLimit < filteredResults.length);

	$effect(() => {
		if (!browser) return;
		const sourceEntries =
			(filterByProviders && enabledProviderIds.length > 0) || selectedSort === 'runtime'
				? results
				: visibleResults;

		const titleTargets: TitleCardItem[] = [];
		for (const entry of sourceEntries) {
			if (entry.kind === 'title') {
				titleTargets.push(entry.item);
			}
		}
		if (titleTargets.length > 0) {
			enricher.enqueue(titleTargets, data.locale, data.region);
		}
	});

	async function executeSearch(rawTerm: string, saveHistory: boolean) {
		if (!browser) return;
		const term = rawTerm.trim();
		const target = term ? `/search?q=${encodeURIComponent(term)}` : '/search';
		const currentTarget = `${page.url.pathname}${page.url.search}`;

		if (!term) {
			requestSeq++;
			activeQuery = '';
			setLastSearchQuery('');
			results = [];
			visibleLimit = PAGE_BATCH_SIZE;
			loading = false;
			fetchError = false;
			if (currentTarget !== target) {
				await goto(target, { replaceState: true, keepFocus: true, noScroll: true });
			}
			return;
		}

		const seq = ++requestSeq;
		loading = true;
		fetchError = false;
		activeQuery = term;
		setLastSearchQuery(term);
		visibleLimit = PAGE_BATCH_SIZE;

		if (saveHistory) {
			history = addSearchHistoryTerm(history, term);
		}

		try {
			await goto(target, {
				replaceState: true,
				keepFocus: true,
				noScroll: true,
				invalidateAll: currentTarget === target && Boolean(data.loadError)
			});
			if (seq !== requestSeq) return;
			if (!saveHistory && data.items.length > 0) {
				history = addSearchHistoryTerm(history, term);
			}
		} catch {
			if (seq === requestSeq) {
				fetchError = true;
			}
		} finally {
			if (seq === requestSeq) {
				loading = false;
			}
		}
	}

	function handleInput(value: string) {
		inputText = value;
		if (debounceTimer) clearTimeout(debounceTimer);

		const trimmed = value.trim();
		if (!trimmed) {
			void executeSearch('', false);
			return;
		}

		if (trimmed.length >= 3) {
			debounceTimer = setTimeout(() => {
				void executeSearch(trimmed, false);
			}, 300);
		}
	}

	function handleFormSubmit(e: SubmitEvent) {
		e.preventDefault();
		if (debounceTimer) clearTimeout(debounceTimer);
		isInputFocused = false;
		void executeSearch(inputText, true);
	}

	function selectSuggestion(term: string) {
		if (debounceTimer) clearTimeout(debounceTimer);
		inputText = term;
		isInputFocused = false;
		void executeSearch(term, true);
	}

	function clearInput() {
		if (debounceTimer) clearTimeout(debounceTimer);
		inputText = '';
		void executeSearch('', false);
	}

	function loadMore() {
		if (visibleLimit < filteredResults.length) {
			visibleLimit = Math.min(filteredResults.length, visibleLimit + PAGE_BATCH_SIZE);
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	robots={data.seo.robots}
	jsonLd={data.seo.jsonLd}
/>

<section class="search-page list-container" aria-labelledby="search-heading">
	<h1 id="search-heading" class="visually-hidden">{t(data.locale, 'searchTitle')}</h1>

	<div class="list-sticky-bars">
		<div class="list-sticky-inner">
			<search class="search-box-wrap">
		<form action="/search" method="GET" class="search-form" onsubmit={handleFormSubmit}>
			<div class="input-wrapper">
				<label for={searchInputId} class="visually-hidden">
					{t(data.locale, 'searchTitle')}
				</label>
				<input
					id={searchInputId}
					type="search"
					name="q"
					class="main-search-input"
					placeholder={t(data.locale, 'searchBarHint')}
					value={inputText}
					oninput={(e) => handleInput(e.currentTarget.value)}
					onfocus={() => (isInputFocused = true)}
					onblur={() => {
						setTimeout(() => {
							isInputFocused = false;
						}, 150);
					}}
					autocorrect="off"
					autocapitalize="none"
					spellcheck="false"
					enterkeyhint="search"
				/>

				{#if inputText.length > 0}
					<button
						type="button"
						class="clear-input-btn"
						aria-label={tw(data.locale, 'close')}
						onclick={clearInput}
					>
						<svg
							viewBox="0 0 24 24"
							width="18"
							height="18"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							aria-hidden="true"
						>
							<path d="M18 6 6 18M6 6l12 12" />
						</svg>
					</button>
				{/if}

				{#if showSuggestionsDropdown}
					<ul class="suggestions-dropdown">
						{#each suggestions as suggestion (suggestion)}
							<li class="suggestion-row">
								<button
									type="button"
									class="suggestion-pick"
									onmousedown={(e) => {
										e.preventDefault();
										selectSuggestion(suggestion);
									}}
								>
									<svg
										viewBox="0 0 24 24"
										width="16"
										height="16"
										fill="none"
										stroke="currentColor"
										stroke-width="2"
										aria-hidden="true"
									>
										<path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
										<path d="M3 3v5h5" />
										<path d="M12 7v5l4 2" />
									</svg>
									<span>{suggestion}</span>
								</button>
								<button
									type="button"
									class="suggestion-remove"
									aria-label={`${t(data.locale, 'delete')} ${suggestion}`}
									onmousedown={(e) => {
										e.preventDefault();
										history = removeSearchHistoryTerm(history, suggestion);
									}}
								>
									<svg
										viewBox="0 0 24 24"
										width="16"
										height="16"
										fill="none"
										stroke="currentColor"
										stroke-width="2"
										aria-hidden="true"
									>
										<path d="M18 6 6 18M6 6l12 12" />
									</svg>
								</button>
							</li>
						{/each}
					</ul>
				{/if}
			</div>

			<button type="submit" class="search-submit-btn">
				<svg
					viewBox="0 0 24 24"
					width="18"
					height="18"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					aria-hidden="true"
				>
					<circle cx="11" cy="11" r="8" />
					<path d="m21 21-4.3-4.3" />
				</svg>
				<span class="submit-label">{t(data.locale, 'searchTitle')}</span>
			</button>
		</form>
	</search>

			{#if activeQuery}
				<ListInfoBar
					locale={data.locale}
					count={filteredResults.length}
					{typeOptions}
					{selectedType}
					onTypeChange={(val) => {
						selectedType = val;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(SEARCH_LIST_NAME, { selectedType: val });
					}}
					{sortOptions}
					{selectedSort}
					{sortAsc}
					onSortChange={(val) => {
						selectedSort = val as SearchSortKey;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(SEARCH_LIST_NAME, { selectedSort: val });
					}}
					onToggleSortDirection={() => {
						sortAsc = !sortAsc;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(SEARCH_LIST_NAME, { sortAsc });
					}}
					{loading}
					{showFilters}
					{anyFilterActive}
					onToggleFilters={() => {
						showFilters = !showFilters;
						saveListPrefs(SEARCH_LIST_NAME, { showFilters });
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
							saveListPrefs(SEARCH_LIST_NAME, {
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
							saveListPrefs(SEARCH_LIST_NAME, { filterByProviders: active });
						}}
						{localFilterText}
						onLocalFilterTextChange={(txt) => {
							localFilterText = txt;
							visibleLimit = PAGE_BATCH_SIZE;
							saveListPrefs(SEARCH_LIST_NAME, { localFilterText: txt });
						}}
					/>
				{/if}
			{/if}
		</div>
	</div>

	{#if activeQuery}
		{#if fetchError}
			<AppErrorView
				title={t(data.locale, 'errorMessageGeneric')}
				message={t(data.locale, 'networkErrorMessage')}
				retryLabel={tw(data.locale, 'retry')}
				onRetry={() => executeSearch(activeQuery, false)}
			/>
		{:else if filteredResults.length === 0 && !loading}
			<AppEmptyState
				title={t(data.locale, 'emptySearchTitle')}
				message={t(data.locale, 'emptySearchMessage')}
			/>
		{:else}
			<AdaptiveCardGrid>
				{#each visibleResults as entry (entry.kind === 'title' ? `title_${entry.item.mediaType}_${entry.item.id}` : `${entry.kind}_${entry.item.id}`)}
					{#if entry.kind === 'title'}
						<TitleCard
							item={entry.item}
							locale={data.locale}
							light={enricher.metaByKey[`${entry.item.mediaType}_${entry.item.id}`] ??
								null}
						/>
					{:else if entry.kind === 'person'}
						<PersonCard person={entry.item} locale={data.locale} isCrew={true} />
					{:else}
						<CollectionCard collection={entry.item} locale={data.locale} />
					{/if}
				{/each}
			</AdaptiveCardGrid>

			<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
		{/if}
	{:else}
		{#if history.length > 0}
			<section class="recent-section" aria-labelledby="recent-heading">
				<div class="recent-header">
					<h2 id="recent-heading" class="recent-title">
						{tw(data.locale, 'recentSearches')}
					</h2>
					<button
						type="button"
						class="clear-history-btn"
						onclick={() => (history = clearSearchHistory())}
					>
						{tw(data.locale, 'clearHistory')}
					</button>
				</div>

				<ul class="recent-chips">
					{#each history.slice(0, 12) as term (term)}
						<li class="recent-chip">
							<button
								type="button"
								class="recent-term-btn"
								onclick={() => selectSuggestion(term)}
							>
								{term}
							</button>
							<button
								type="button"
								class="recent-remove-btn"
								aria-label={`${t(data.locale, 'delete')} ${term}`}
								onclick={() => (history = removeSearchHistoryTerm(history, term))}
							>
								&times;
							</button>
						</li>
					{/each}
				</ul>
			</section>
		{/if}

		<AppEmptyState
			title={t(data.locale, 'searchTitle')}
			message={t(data.locale, 'searchBarHint')}
			actionLabel={tw(data.locale, 'exploreCatalogCta')}
			actionHref="/discover"
		/>
	{/if}
</section>

<style>
	.search-page {
		display: flex;
		flex-direction: column;
		padding-block-end: var(--space-xl);
		overflow-anchor: none;
	}

	.search-box-wrap {
		padding: var(--space-lg) var(--space-sm);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.search-form {
		display: flex;
		align-items: stretch;
		gap: var(--space-sm);
		width: 100%;
	}

	.input-wrapper {
		position: relative;
		flex: 1 1 auto;
		min-inline-size: 0;
		display: flex;
		align-items: center;
	}

	.main-search-input {
		box-sizing: border-box;
		width: 100%;
		min-height: 44px;
		padding: var(--space-sm) var(--space-xxl) var(--space-sm) var(--space-md);
		border-radius: var(--radius-xs);
		border: 1px solid var(--color-text);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: max(1rem, var(--text-body-md));
	}

	.main-search-input::placeholder {
		color: var(--color-text-muted);
	}

	.main-search-input::-webkit-search-cancel-button {
		display: none;
	}

	.clear-input-btn {
		position: absolute;
		inset-inline-end: var(--space-xs);
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 32px;
		height: 32px;
		border: none;
		border-radius: var(--radius-xs);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
	}

	.clear-input-btn:hover {
		color: var(--color-text);
	}

	.search-submit-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-xs);
		min-height: 44px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-xs);
		border: 1px solid var(--color-primary);
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-weight: 700;
		font-size: var(--text-body-md);
		cursor: pointer;
		flex-shrink: 0;
	}

	.search-submit-btn:hover {
		background-color: var(--color-primary-hover);
		border-color: var(--color-primary-hover);
	}

	.suggestions-dropdown {
		position: absolute;
		inset-block-start: calc(100% + var(--space-xs));
		inset-inline: 0;
		z-index: 30;
		margin: 0;
		padding: 0;
		list-style: none;
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-border);
		background-color: var(--color-surface-elevated);
		box-shadow: 0 8px 24px rgba(0, 0, 0, 0.55);
		overflow: clip;
	}

	.suggestion-row {
		display: flex;
		align-items: center;
		border-block-end: 1px solid var(--color-border);
	}

	.suggestion-row:last-child {
		border-block-end: none;
	}

	.suggestion-pick {
		flex: 1 1 auto;
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		min-height: 40px;
		padding: var(--space-xs) var(--space-md);
		border: none;
		background: transparent;
		color: var(--color-text);
		text-align: start;
		cursor: pointer;
		min-inline-size: 0;
	}

	.suggestion-pick:hover {
		background-color: var(--color-surface-secondary);
		color: var(--color-primary);
	}

	.suggestion-pick span {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.suggestion-remove {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 36px;
		min-height: 40px;
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		flex-shrink: 0;
	}

	.suggestion-remove:hover {
		color: var(--color-error);
	}

	.recent-section {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-lg) var(--space-sm) 0;
	}

	.recent-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
	}

	.recent-title {
		font-size: var(--text-title-sm);
		font-weight: 700;
		color: var(--color-text-muted);
	}

	.clear-history-btn {
		padding: var(--space-xxs) var(--space-sm);
		border-radius: var(--radius-xs);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.clear-history-btn:hover {
		color: var(--color-text);
		border-color: var(--color-primary);
	}

	.recent-chips {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-sm);
		list-style: none;
		padding: 0;
	}

	.recent-chip {
		display: inline-flex;
		align-items: center;
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		overflow: clip;
	}

	.recent-term-btn {
		padding: var(--space-xs) var(--space-sm) var(--space-xs) var(--space-md);
		border: none;
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.recent-term-btn:hover {
		color: var(--color-primary);
	}

	.recent-remove-btn {
		padding: var(--space-xs) var(--space-sm);
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
		line-height: 1;
		cursor: pointer;
	}

	.recent-remove-btn:hover {
		color: var(--color-error);
	}

	@media (max-width: 480px) {
		.submit-label {
			display: none;
		}

		.search-submit-btn {
			padding-inline: var(--space-md);
		}
	}
</style>
