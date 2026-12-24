<script lang="ts">
	import { browser } from '$app/environment';
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import AdaptiveCardGrid from '$lib/components/core/AdaptiveCardGrid.svelte';
	import AppEmptyState from '$lib/components/core/AppEmptyState.svelte';
	import type { GenreOption } from '$lib/components/core/GenresDialog.svelte';
	import InfiniteScrollSentinel from '$lib/components/core/InfiniteScrollSentinel.svelte';
	import ListFilterPanel from '$lib/components/core/ListFilterPanel.svelte';
	import ListInfoBar, { type SelectOption } from '$lib/components/core/ListInfoBar.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TitleCard from '$lib/components/titles/TitleCard.svelte';
	import { t, translateDepartment, translateGenre, translateJob, tw } from '$lib/i18n';
	import type { PersonCredit } from '$lib/types/tmdb';
	import { createTitleLightEnricher } from '$lib/utils/light-enrichment.svelte';
	import { loadListPrefs, saveListPrefs } from '$lib/utils/list-preferences';
	import { normalizeForSearch } from '$lib/utils/text';
	import { untrack } from 'svelte';
	import type { PageData } from './$types';

	type PersonTitlesSortKey =
		| 'releaseDate'
		| 'alphabetically'
		| 'rating'
		| 'runtime'
		| 'addedOrder';

	const PAGE_BATCH_SIZE = 24;
	const SHARED_PERSON_LIST_NAME = 'person_titles';
	const VALID_TYPES = ['', 'movie', 'tv', 'miniseries'] as const;
	const VALID_SORTS: readonly PersonTitlesSortKey[] = [
		'releaseDate',
		'alphabetically',
		'rating',
		'runtime',
		'addedOrder'
	];

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	const enricher = createTitleLightEnricher();

	function resolveRole(urlRole: string | null): 'cast' | 'crew' {
		if (urlRole === 'crew') return 'crew';
		if (urlRole === 'cast') return 'cast';
		return data.initialRole === 'crew' ||
			(data.person.castCredits.length === 0 && data.person.crewCredits.length > 0)
			? 'crew'
			: 'cast';
	}

	let activeRole = $state<'cast' | 'crew'>(
		untrack(() => resolveRole(page.url.searchParams.get('role')))
	);
	let enabledProviderIds = $state<number[]>(untrack(() => [...data.enabledProviderIds]));
	let selectedType = $state('');
	let selectedSort = $state<PersonTitlesSortKey>('releaseDate');
	let sortAsc = $state(false);
	let showFilters = $state(false);
	let selectedGenreIds = $state<number[]>([]);
	let excludeGenres = $state(false);
	let filterByProviders = $state(false);
	let localFilterText = $state('');
	let visibleLimit = $state(PAGE_BATCH_SIZE);

	const person = $derived(data.person);
	const personListKey = $derived(`person_titles_${person.id}`);

	$effect(() => {
		activeRole = resolveRole(page.url.searchParams.get('role'));
		enabledProviderIds = [...data.enabledProviderIds];
		visibleLimit = PAGE_BATCH_SIZE;

		if (browser) {
			const sharedSaved = loadListPrefs<PersonTitlesSortKey>({
				listName: SHARED_PERSON_LIST_NAME,
				validTypes: VALID_TYPES,
				validSorts: VALID_SORTS,
				defaults: {
					showFilters: false,
					selectedType: '',
					selectedSort: 'releaseDate',
					sortAsc: false,
					selectedGenreIds: [],
					excludeGenres: false,
					filterByProviders: false,
					localFilterText: ''
				}
			});
			const personSaved = loadListPrefs<PersonTitlesSortKey>({
				listName: personListKey,
				validTypes: VALID_TYPES,
				validSorts: VALID_SORTS,
				defaults: sharedSaved
			});
			showFilters = personSaved.showFilters;
			selectedType = personSaved.selectedType;
			selectedSort = personSaved.selectedSort;
			sortAsc = personSaved.sortAsc;
			selectedGenreIds = personSaved.selectedGenreIds;
			excludeGenres = personSaved.excludeGenres;
			filterByProviders = personSaved.filterByProviders;
			localFilterText = personSaved.localFilterText;
		}
	});

	const sourceCredits = $derived<PersonCredit[]>(
		activeRole === 'crew' ? person.crewCredits : person.castCredits
	);

	const availableGenres = $derived.by<GenreOption[]>(() => {
		const ids = new Set<number>();
		for (const credit of sourceCredits) {
			for (const gid of credit.genreIds) {
				ids.add(gid);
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
		{ value: 'releaseDate', label: t(data.locale, 'sortReleaseDate') },
		{ value: 'alphabetically', label: t(data.locale, 'sortAlphabetically') },
		{ value: 'rating', label: t(data.locale, 'sortRating') },
		{ value: 'runtime', label: t(data.locale, 'sortRuntime') },
		{ value: 'addedOrder', label: t(data.locale, 'sortAddedOrder') }
	]);

	const anyFilterActive = $derived(
		selectedGenreIds.length > 0 ||
			(filterByProviders && enabledProviderIds.length > 0) ||
			localFilterText.trim().length > 0
	);

	const filteredCredits = $derived.by(() => {
		const query = normalizeForSearch(localFilterText.trim());
		const activeProviders = filterByProviders && enabledProviderIds.length > 0;
		const isCrew = activeRole === 'crew';

		const list = sourceCredits.filter((credit) => {
			const light = enricher.metaByKey[`${credit.mediaType}_${credit.id}`];

			if (selectedType === 'miniseries') {
				if (credit.mediaType !== 'tv' || light?.type !== 'Miniseries') return false;
			} else if (selectedType === 'movie' || selectedType === 'tv') {
				if (credit.mediaType !== selectedType) return false;
			}

			if (query) {
				const matchesTitle = normalizeForSearch(credit.title).includes(query);
				const matchesRole = normalizeForSearch(credit.role).includes(query);
				const matchesTranslatedJob =
					isCrew && credit.role
						? normalizeForSearch(translateJob(credit.role, data.locale)).includes(query)
						: false;
				const matchesDept = credit.department
					? normalizeForSearch(translateDepartment(credit.department, data.locale)).includes(query)
					: false;
				if (!matchesTitle && !matchesRole && !matchesTranslatedJob && !matchesDept) {
					return false;
				}
			}

			if (selectedGenreIds.length > 0) {
				const hasAny = credit.genreIds.some((id) => selectedGenreIds.includes(id));
				if (excludeGenres ? hasAny : !hasAny) return false;
			}

			if (activeProviders) {
				if (!light) return false;
				if (!light.providerIds.some((id) => enabledProviderIds.includes(id))) {
					return false;
				}
			}

			return true;
		});

		if (selectedSort === 'addedOrder') {
			return sortAsc ? list : [...list].reverse();
		}

		const collator = new Intl.Collator(data.locale, { sensitivity: 'base' });
		const sorted = [...list].sort((a, b) => {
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

	const visibleCredits = $derived(filteredCredits.slice(0, visibleLimit));
	const hasMore = $derived(visibleLimit < filteredCredits.length);

	$effect(() => {
		if (!browser) return;
		const requiresFullEnrichment =
			(filterByProviders && enabledProviderIds.length > 0) ||
			selectedSort === 'runtime' ||
			selectedType === 'miniseries';

		const targets = requiresFullEnrichment ? sourceCredits : visibleCredits;
		if (targets.length > 0) {
			enricher.enqueue(targets, data.locale, data.region);
		}
	});

	function selectRole(nextRole: 'cast' | 'crew') {
		if (nextRole === activeRole) return;
		activeRole = nextRole;
		visibleLimit = PAGE_BATCH_SIZE;
		if (browser) {
			const url = new URL(window.location.href);
			url.pathname = `/person/${person.id}/credits`;
			url.searchParams.set('role', nextRole);
			void goto(`${url.pathname}${url.search}`, {
				replaceState: true,
				keepFocus: true,
				noScroll: true
			});
		}
	}

	function loadMore() {
		if (visibleLimit < filteredCredits.length) {
			visibleLimit = Math.min(filteredCredits.length, visibleLimit + PAGE_BATCH_SIZE);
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

<div class="person-credits-page list-container">
	<header class="credits-header">
		<nav class="breadcrumb" aria-label="Breadcrumb">
			<a class="crumb-link" href={`/person/${person.id}`}>{person.name}</a>
		</nav>

		<h1 class="page-heading">
			{person.name} — {tw(data.locale, 'filmography')}
		</h1>

		<div class="role-tabs" role="tablist" aria-label={person.name}>
			<button
				type="button"
				role="tab"
				class="role-tab"
				aria-selected={activeRole === 'cast'}
				onclick={() => selectRole('cast')}
			>
				{t(data.locale, 'cast')} ({person.castCredits.length})
			</button>
			<button
				type="button"
				role="tab"
				class="role-tab"
				aria-selected={activeRole === 'crew'}
				onclick={() => selectRole('crew')}
			>
				{t(data.locale, 'crew')} ({person.crewCredits.length})
			</button>
		</div>
	</header>

	<div class="list-sticky-bars">
		<div class="list-sticky-inner">
			<ListInfoBar
				locale={data.locale}
				count={filteredCredits.length}
				{typeOptions}
				{selectedType}
				onTypeChange={(val) => {
					selectedType = val;
					visibleLimit = PAGE_BATCH_SIZE;
					saveListPrefs(SHARED_PERSON_LIST_NAME, { selectedType: val });
					saveListPrefs(personListKey, { selectedType: val });
				}}
				{sortOptions}
				{selectedSort}
				{sortAsc}
				onSortChange={(val) => {
					selectedSort = val as PersonTitlesSortKey;
					visibleLimit = PAGE_BATCH_SIZE;
					saveListPrefs(SHARED_PERSON_LIST_NAME, { selectedSort: val });
					saveListPrefs(personListKey, { selectedSort: val });
				}}
				onToggleSortDirection={() => {
					sortAsc = !sortAsc;
					visibleLimit = PAGE_BATCH_SIZE;
					saveListPrefs(SHARED_PERSON_LIST_NAME, { sortAsc });
					saveListPrefs(personListKey, { sortAsc });
				}}
				{showFilters}
				{anyFilterActive}
				onToggleFilters={() => {
					showFilters = !showFilters;
					saveListPrefs(SHARED_PERSON_LIST_NAME, { showFilters });
					saveListPrefs(personListKey, { showFilters });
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
						saveListPrefs(SHARED_PERSON_LIST_NAME, { excludeGenres: excl });
						saveListPrefs(personListKey, {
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
						saveListPrefs(SHARED_PERSON_LIST_NAME, { filterByProviders: active });
						saveListPrefs(personListKey, { filterByProviders: active });
					}}
					{localFilterText}
					onLocalFilterTextChange={(txt) => {
						localFilterText = txt;
						visibleLimit = PAGE_BATCH_SIZE;
						saveListPrefs(personListKey, { localFilterText: txt });
					}}
				/>
			{/if}
		</div>
	</div>

	{#if filteredCredits.length === 0}
		<AppEmptyState
			title={localFilterText ? t(data.locale, 'emptySearchTitle') : t(data.locale, 'emptyCreditsTitle')}
			message={localFilterText ? t(data.locale, 'emptySearchMessage') : t(data.locale, 'emptyCreditsMessage')}
		/>
	{:else}
		<AdaptiveCardGrid>
			{#each visibleCredits as credit (`${activeRole}-${credit.mediaType}-${credit.id}`)}
				<TitleCard
					item={credit}
					locale={data.locale}
					light={enricher.metaByKey[`${credit.mediaType}_${credit.id}`] ?? null}
					roleText={activeRole === 'crew' && credit.role
						? translateJob(credit.role, data.locale)
						: credit.role}
				/>
			{/each}
		</AdaptiveCardGrid>

		<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
	{/if}
</div>

<style>
	.person-credits-page {
		display: flex;
		flex-direction: column;
		padding-block: var(--space-md) var(--space-xl);
		overflow-anchor: none;
	}

	.credits-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding-block-end: var(--space-md);
		padding-inline: var(--space-sm);
	}

	@media (min-width: 601px) {
		.credits-header {
			padding-inline: 0;
		}
	}

	.breadcrumb {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-sm);
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.crumb-link {
		color: var(--color-primary);
		font-weight: 600;
	}

	.crumb-link:hover {
		text-decoration: underline;
	}

	.page-heading {
		font-size: clamp(1.35rem, 2.5vw, 1.85rem);
		font-weight: 800;
		line-height: 1.2;
	}

	.role-tabs {
		display: flex;
		gap: var(--space-sm);
		margin-block-start: var(--space-xs);
	}

	.role-tab {
		padding: var(--space-xs) var(--space-lg);
		min-height: 38px;
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
		font-weight: 600;
		cursor: pointer;
	}

	.role-tab:hover {
		border-color: var(--color-primary);
		color: var(--color-text);
	}

	.role-tab[aria-selected='true'] {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
		color: var(--color-on-primary);
	}
</style>
