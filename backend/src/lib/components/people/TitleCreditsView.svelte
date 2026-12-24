<script lang="ts">
	import { browser } from '$app/environment';
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { PERSON_GRID_VIEW_STORAGE_KEY } from '$lib/constants/app';
	import {
		t,
		translateDepartment,
		translateJob,
		tw,
		type SupportedLocale
	} from '$lib/i18n';
	import type { PersonSummary } from '$lib/types/tmdb';
	import { normalizeForSearch } from '$lib/utils/text';
	import { onMount, untrack } from 'svelte';
	import AdaptiveCardGrid from '../core/AdaptiveCardGrid.svelte';
	import AppEmptyState from '../core/AppEmptyState.svelte';
	import InfiniteScrollSentinel from '../core/InfiniteScrollSentinel.svelte';
	import ListInfoBar, { type SelectOption } from '../core/ListInfoBar.svelte';
	import PersonCard from './PersonCard.svelte';
	import PersonChip from './PersonChip.svelte';

	export interface BreadcrumbItem {
		label: string;
		href: string;
	}

	type PersonSortKey = 'original' | 'name' | 'job' | 'department';

	interface Props {
		locale: SupportedLocale;
		heading: string;
		breadcrumbs: BreadcrumbItem[];
		cast: PersonSummary[];
		crew: PersonSummary[];
		initialRole: 'cast' | 'crew';
		basePath: string;
	}

	const PAGE_BATCH_SIZE = 48;

	let { locale, heading, breadcrumbs, cast, crew, initialRole, basePath }: Props = $props();

	const searchInputId = $props.id();

	function resolveRole(urlRole: string | null): 'cast' | 'crew' {
		if (urlRole === 'crew') return 'crew';
		if (urlRole === 'cast') return 'cast';
		return initialRole === 'crew' || (cast.length === 0 && crew.length > 0) ? 'crew' : 'cast';
	}

	let activeRole = $state<'cast' | 'crew'>(
		untrack(() => resolveRole(page.url.searchParams.get('role')))
	);
	let selectedSort = $state<PersonSortKey>('original');
	let sortAsc = $state(true);
	let showFilters = $state(false);
	let searchText = $state('');
	let isGridView = $state(false);
	let visibleLimit = $state(PAGE_BATCH_SIZE);
	let statusAnnouncement = $state('');

	$effect(() => {
		activeRole = resolveRole(page.url.searchParams.get('role'));
	});

	onMount(() => {
		try {
			isGridView = localStorage.getItem(PERSON_GRID_VIEW_STORAGE_KEY) === 'true';
		} catch {
			// Ignore storage read errors in restricted environments.
		}
	});

	const sortOptions = $derived<SelectOption[]>(
		activeRole === 'cast'
			? [
					{ value: 'original', label: t(locale, 'cast') },
					{ value: 'name', label: t(locale, 'sortAlphabetically') }
				]
			: [
					{ value: 'original', label: t(locale, 'cast') },
					{ value: 'name', label: t(locale, 'sortAlphabetically') },
					{ value: 'job', label: t(locale, 'job') },
					{ value: 'department', label: t(locale, 'department') }
				]
	);

	const sourceList = $derived(activeRole === 'crew' ? crew : cast);

	const filteredPeople = $derived.by(() => {
		const query = normalizeForSearch(searchText.trim());
		const isCrew = activeRole === 'crew';

		let list = sourceList;
		if (query) {
			list = sourceList.filter((person) => {
				if (normalizeForSearch(person.name).includes(query)) return true;
				if (normalizeForSearch(person.role).includes(query)) return true;
				if (isCrew && person.role) {
					if (normalizeForSearch(translateJob(person.role, locale)).includes(query)) return true;
				}
				if (person.department) {
					if (normalizeForSearch(translateDepartment(person.department, locale)).includes(query)) {
						return true;
					}
				}
				return false;
			});
		}

		if (selectedSort === 'original') {
			return sortAsc ? list : [...list].reverse();
		}

		const collator = new Intl.Collator(locale, { sensitivity: 'base' });
		const sorted = [...list].sort((a, b) => {
			let cmp = 0;
			if (selectedSort === 'name') {
				cmp = collator.compare(a.name, b.name);
			} else if (selectedSort === 'job') {
				const jobA = translateJob(a.role, locale);
				const jobB = translateJob(b.role, locale);
				cmp = collator.compare(jobA, jobB);
			} else if (selectedSort === 'department') {
				const deptA = translateDepartment(a.department ?? '', locale);
				const deptB = translateDepartment(b.department ?? '', locale);
				cmp = collator.compare(deptA, deptB);
			}
			if (cmp === 0) {
				cmp = collator.compare(a.name, b.name);
			}
			return sortAsc ? cmp : -cmp;
		});

		return sorted;
	});

	const visiblePeople = $derived(filteredPeople.slice(0, visibleLimit));
	const hasMore = $derived(visibleLimit < filteredPeople.length);

	function selectRole(nextRole: 'cast' | 'crew') {
		if (nextRole === activeRole) return;
		activeRole = nextRole;
		visibleLimit = PAGE_BATCH_SIZE;
		if (nextRole === 'cast' && (selectedSort === 'job' || selectedSort === 'department')) {
			selectedSort = 'original';
		}
		if (browser) {
			const url = new URL(window.location.href);
			url.pathname = basePath;
			url.searchParams.set('role', nextRole);
			void goto(`${url.pathname}${url.search}`, {
				replaceState: true,
				keepFocus: true,
				noScroll: true
			});
		}
	}

	function handleSortChange(val: string) {
		selectedSort = val as PersonSortKey;
		visibleLimit = PAGE_BATCH_SIZE;
		statusAnnouncement = `${filteredPeople.length}`;
	}

	function handleToggleSortDirection() {
		sortAsc = !sortAsc;
		visibleLimit = PAGE_BATCH_SIZE;
		statusAnnouncement = `${filteredPeople.length}`;
	}

	function toggleGridView() {
		isGridView = !isGridView;
		if (browser) {
			try {
				localStorage.setItem(PERSON_GRID_VIEW_STORAGE_KEY, String(isGridView));
			} catch {
				// Ignore storage write errors.
			}
		}
	}

	function loadMore() {
		if (visibleLimit < filteredPeople.length) {
			visibleLimit = Math.min(filteredPeople.length, visibleLimit + PAGE_BATCH_SIZE);
		}
	}
</script>

<div class="credits-page list-container">
	<header class="credits-header">
		{#if breadcrumbs.length > 0}
			<nav class="breadcrumb" aria-label="Breadcrumb">
				{#each breadcrumbs as crumb, idx (crumb.href)}
					{#if idx > 0}
						<span aria-hidden="true">/</span>
					{/if}
					<a class="crumb-link" href={crumb.href}>{crumb.label}</a>
				{/each}
			</nav>
		{/if}

		<h1 class="page-heading">{heading}</h1>

		<div class="role-tabs" role="tablist" aria-label={heading}>
			<button
				type="button"
				role="tab"
				class="role-tab"
				aria-selected={activeRole === 'cast'}
				onclick={() => selectRole('cast')}
			>
				{t(locale, 'cast')} ({cast.length})
			</button>
			<button
				type="button"
				role="tab"
				class="role-tab"
				aria-selected={activeRole === 'crew'}
				onclick={() => selectRole('crew')}
			>
				{t(locale, 'crew')} ({crew.length})
			</button>
		</div>
	</header>

	{#snippet viewSwitchBtn()}
		<button
			type="button"
			class="view-toggle-btn"
			aria-pressed={isGridView}
			aria-label={isGridView ? tw(locale, 'viewCards') : tw(locale, 'viewChips')}
			onclick={toggleGridView}
		>
			{#if isGridView}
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
					<line x1="8" x2="21" y1="6" y2="6" />
					<line x1="8" x2="21" y1="12" y2="12" />
					<line x1="8" x2="21" y1="18" y2="18" />
					<line x1="3" x2="3.01" y1="6" y2="6" />
					<line x1="3" x2="3.01" y1="12" y2="12" />
					<line x1="3" x2="3.01" y1="18" y2="18" />
				</svg>
			{:else}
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
					<rect width="7" height="7" x="3" y="3" rx="1" />
					<rect width="7" height="7" x="14" y="3" rx="1" />
					<rect width="7" height="7" x="14" y="14" rx="1" />
					<rect width="7" height="7" x="3" y="14" rx="1" />
				</svg>
			{/if}
		</button>
	{/snippet}

	<div class="list-sticky-bars">
		<div class="list-sticky-inner">
			<ListInfoBar
				{locale}
				count={filteredPeople.length}
				{sortOptions}
				{selectedSort}
				{sortAsc}
				onSortChange={handleSortChange}
				onToggleSortDirection={handleToggleSortDirection}
				{showFilters}
				anyFilterActive={searchText.trim().length > 0}
				onToggleFilters={() => (showFilters = !showFilters)}
				trailing={viewSwitchBtn}
			/>

			{#if showFilters}
				<search class="person-filter-panel">
					<label for={searchInputId} class="visually-hidden">{t(locale, 'searchPerson')}</label>
					<input
						id={searchInputId}
						type="search"
						class="person-filter-input"
						placeholder={t(locale, 'searchPerson')}
						value={searchText}
						oninput={(e) => {
							searchText = e.currentTarget.value;
							visibleLimit = PAGE_BATCH_SIZE;
						}}
						autocorrect="off"
						autocapitalize="none"
						spellcheck="false"
					/>
				</search>
			{/if}
		</div>
	</div>

	<p role="status" class="visually-hidden">{statusAnnouncement}</p>

	{#if filteredPeople.length === 0}
		<AppEmptyState
			title={t(locale, 'emptyPeopleFound')}
			message={searchText ? t(locale, 'emptySearchMessage') : ''}
		/>
	{:else if isGridView}
		<div class="chips-grid">
			{#each visiblePeople as person (`${activeRole}-chip-${person.id}`)}
				<PersonChip
					{person}
					roleText={activeRole === 'crew' ? translateJob(person.role, locale) : person.role}
					contextTitle={heading}
					isCrew={activeRole === 'crew'}
				/>
			{/each}
		</div>
		<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
	{:else}
		<AdaptiveCardGrid>
			{#each visiblePeople as person (`${activeRole}-card-${person.id}`)}
				<PersonCard
					{person}
					{locale}
					isCrew={activeRole === 'crew'}
					contextTitle={heading}
				/>
			{/each}
		</AdaptiveCardGrid>
		<InfiniteScrollSentinel {hasMore} onLoadMore={loadMore} />
	{/if}
</div>

<style>
	.credits-page {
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

	.view-toggle-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 34px;
		min-height: 34px;
		padding: var(--space-xs);
		border-radius: var(--radius-full);
		border: none;
		background-color: transparent;
		color: var(--color-text);
		cursor: pointer;
		flex-shrink: 0;
		transition: background-color 150ms ease;
	}

	.view-toggle-btn:hover {
		background-color: var(--color-surface);
	}

	.person-filter-panel {
		padding: var(--space-sm);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.person-filter-input {
		box-sizing: border-box;
		width: 100%;
		min-height: 38px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-xs);
		border: 1px solid var(--color-text);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: max(1rem, var(--text-body-md));
	}

	.person-filter-input::placeholder {
		color: var(--color-text-muted);
	}

	.chips-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(124px, 1fr));
		gap: var(--space-sm);
		padding: var(--space-sm);
	}

	.chips-grid > :global(*) {
		width: 100%;
		max-width: var(--person-chip-max-extent);
		justify-self: center;
	}

	@media (max-width: 600px) {
		.chips-grid {
			grid-template-columns: repeat(auto-fill, minmax(108px, 1fr));
		}
	}

	@media (min-width: 601px) {
		.chips-grid {
			padding-inline: 0;
		}
	}
</style>
