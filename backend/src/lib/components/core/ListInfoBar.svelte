<script lang="ts">
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { Snippet } from 'svelte';

	export interface SelectOption {
		value: string;
		label: string;
	}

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
</script>

<div class="info-bar">
	<div class="info-leading">
		{#if typeOptions.length > 0 && onTypeChange}
			<label for={typeSelectId} class="visually-hidden">{t(locale, 'allTypes')}</label>
			<select
				id={typeSelectId}
				class="info-select type-select"
				value={selectedType}
				onchange={(e) => onTypeChange(e.currentTarget.value)}
			>
				{#each typeOptions as opt (opt.value)}
					<option value={opt.value}>{opt.label}</option>
				{/each}
			</select>
		{/if}

		<span class="item-count">{count}</span>

		{#if loading}
			<span class="mini-spinner" aria-hidden="true"></span>
		{/if}
	</div>

	<div class="info-trailing">
		{#if sortOptions.length > 0}
			<label for={sortSelectId} class="visually-hidden">{tw(locale, 'sortByLabel')}</label>
			<select
				id={sortSelectId}
				class="info-select sort-select"
				value={selectedSort}
				onchange={(e) => onSortChange(e.currentTarget.value)}
			>
				{#each sortOptions as opt (opt.value)}
					<option value={opt.value}>{opt.label}</option>
				{/each}
			</select>

			<button
				type="button"
				class="icon-btn"
				aria-pressed={!sortAsc}
				aria-label={tw(locale, 'toggleSortDirection')}
				onclick={onToggleSortDirection}
			>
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
					{#if sortAsc}
						<path d="m3 8 4-4 4 4" />
						<path d="M7 4v16" />
						<path d="M11 12h4" />
						<path d="M11 16h7" />
						<path d="M11 20h10" />
					{:else}
						<path d="m3 16 4 4 4-4" />
						<path d="M7 20V4" />
						<path d="M11 4h10" />
						<path d="M11 8h7" />
						<path d="M11 12h4" />
					{/if}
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
						width="18"
						height="18"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
						aria-hidden="true"
					>
						<path d="M13.013 3H2l8 9.46V19l4 2v-8.54l.9-1.055" />
						<path d="m22 3-5 5" />
						<path d="m17 3 5 5" />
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
						<polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3" />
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
		min-height: 46px;
		padding: var(--space-xs) var(--space-sm);
		background-color: var(--color-info-bar-bg);
		border-block-end: 1px solid var(--color-border);
		flex-wrap: wrap;
	}

	.info-leading {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		min-inline-size: 0;
	}

	.info-trailing {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		margin-inline-start: auto;
		min-inline-size: 0;
	}

	.item-count {
		padding: var(--space-xxs) var(--space-sm);
		border-radius: var(--radius-xs);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: var(--text-body-md);
		font-weight: 600;
		font-variant-numeric: tabular-nums;
	}

	.info-select {
		min-height: 34px;
		max-width: 180px;
		padding: var(--space-xs) var(--space-sm);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.info-select:hover {
		border-color: var(--color-primary);
	}

	.icon-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 34px;
		min-height: 34px;
		padding: var(--space-xs);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text);
		cursor: pointer;
		flex-shrink: 0;
	}

	.icon-btn:hover {
		border-color: var(--color-primary);
	}

	.filter-toggle.has-active-filters {
		color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.mini-spinner {
		width: 16px;
		height: 16px;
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

	@media (max-width: 600px) {
		.info-select {
			max-width: 135px;
		}
	}
</style>
