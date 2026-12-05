<script lang="ts" module>
	export type { SelectOption } from './AppSelect.svelte';
</script>

<script lang="ts">
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { Snippet } from 'svelte';
	import AppSelect, { type SelectOption } from './AppSelect.svelte';

	interface Props {
		locale: SupportedLocale;
		count: number;
		typeOptions?: SelectOption[];
		selectedType?: string;
		onTypeChange?: (value: string) => void;
		sortOptions: SelectOption[];
		selectedSort: string;
		sortAsc: boolean;
		onSortChange: (value: string) => void;
		onToggleSortDirection: () => void;
		loading?: boolean;
		showFilters?: boolean;
		anyFilterActive?: boolean;
		onToggleFilters?: () => void;
		trailing?: Snippet;
	}

	let {
		locale,
		count,
		typeOptions = [],
		selectedType = '',
		onTypeChange,
		sortOptions,
		selectedSort,
		sortAsc,
		onSortChange,
		onToggleSortDirection,
		loading = false,
		showFilters = false,
		anyFilterActive = false,
		onToggleFilters,
		trailing
	}: Props = $props();

	const uid = $props.id();
	const typeSelectId = `${uid}-type`;
	const sortSelectId = `${uid}-sort`;

	const hasTypeSelector = $derived(typeOptions.length > 0 && Boolean(onTypeChange));
	const isTypeActive = $derived(hasTypeSelector && selectedType !== '');
	const showCount = $derived(count > 0 || !loading);
</script>

<div class="info-bar">
	<div class="info-leading">
		{#if showCount}
			<span class="item-count" class:is-active={isTypeActive}>{count}</span>
		{/if}

		{#if hasTypeSelector && onTypeChange}
			<label for={typeSelectId} class="visually-hidden">{t(locale, 'allTypes')}</label>
			<AppSelect
				id={typeSelectId}
				name="type"
				variant="flat"
				active={isTypeActive}
				value={selectedType}
				options={typeOptions}
				onChange={onTypeChange}
			/>
		{/if}

		{#if loading}
			<span class="mini-spinner" aria-hidden="true"></span>
		{/if}
	</div>

	<div class="info-trailing">
		{#if sortOptions.length > 0}
			<label for={sortSelectId} class="visually-hidden">{tw(locale, 'sortByLabel')}</label>
			<AppSelect
				id={sortSelectId}
				name="sort"
				variant="flat"
				arrowDirection={sortAsc ? 'down' : 'up'}
				value={selectedSort}
				options={sortOptions}
				onChange={onSortChange}
			/>

			<button
				type="button"
				class="icon-btn"
				aria-pressed={!sortAsc}
				aria-label={tw(locale, 'toggleSortDirection')}
				onclick={onToggleSortDirection}
			>
				<svg
					viewBox="0 0 24 24"
					width="20"
					height="20"
					fill="currentColor"
					aria-hidden="true"
				>
					<path
						d="M16 17.01V10h-2v7.01h-3L15 21l4-3.99h-3zM9 3L5 6.99h3V14h2V6.99h3L9 3z"
					/>
				</svg>
			</button>
		{/if}

		{#if trailing}
			{@render trailing()}
		{/if}

		{#if onToggleFilters}
			<button
				type="button"
				class="icon-btn filter-toggle"
				class:has-active-filters={anyFilterActive}
				aria-expanded={showFilters}
				aria-label={tw(locale, 'toggleFilters')}
				onclick={onToggleFilters}
			>
				{#if showFilters}
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="currentColor"
						aria-hidden="true"
					>
						<path
							d="M10.83 8H21V6H8.83l2 2zm5 5H18v-2h-4.17l2 2zM14 16.83V18h-4v-2h3.17l-3-3H6v-2h2.17l-3-3H3V6h.17L1.39 4.22 2.8 2.81l18.38 18.38-1.41 1.41L14 16.83z"
						/>
					</svg>
				{:else}
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="currentColor"
						aria-hidden="true"
					>
						<path d="M10 18h4v-2h-4v2zM3 6v2h18V6H3zm3 7h12v-2H6v2z" />
					</svg>
				{/if}
			</button>
		{/if}
	</div>
</div>

<style>
	.info-bar {
		display: flex;
		align-items: safe center;
		justify-content: space-between;
		gap: var(--space-sm);
		min-height: 44px;
		padding: var(--space-xxs) var(--space-sm);
		background-color: var(--color-info-bar-bg);
		border-block-end: 1px solid var(--color-border);
		flex-wrap: wrap;
	}

	.info-leading {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		min-inline-size: 0;
	}

	.info-trailing {
		display: flex;
		align-items: center;
		gap: var(--space-xxs);
		margin-inline-start: auto;
		min-inline-size: 0;
	}

	.item-count {
		padding-inline-start: var(--space-xs);
		color: var(--color-text);
		font-size: var(--text-body-lg);
		font-variant-numeric: tabular-nums;
	}

	.item-count.is-active {
		color: var(--color-primary);
	}

	.icon-btn {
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
		transition:
			background-color 150ms ease,
			color 150ms ease;
	}

	.icon-btn:hover {
		background-color: var(--color-surface);
	}

	.filter-toggle {
		background-color: var(--color-surface);
	}

	.filter-toggle:hover {
		background-color: var(--color-surface-elevated);
	}

	.filter-toggle.has-active-filters {
		color: var(--color-primary);
	}

	.mini-spinner {
		width: 16px;
		height: 16px;
		margin-inline-start: var(--space-xs);
		border-radius: var(--radius-full);
		border: 2px solid var(--color-outline);
		border-block-start-color: var(--color-primary);
		animation: spin 700ms linear infinite;
		flex-shrink: 0;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
</style>
