<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';
	import type { Snippet } from 'svelte';
	import GenresDialog, { type GenreOption } from './GenresDialog.svelte';
	import ProvidersDialog from './ProvidersDialog.svelte';

	interface Props {
		locale: SupportedLocale;
		region: string;
		genres: GenreOption[];
		selectedGenreIds: number[];
		excludeGenres: boolean;
		onGenresChange: (genreIds: number[], exclude: boolean) => void;
		enabledProviderIds: number[];
		filterByProviders: boolean;
		onEnabledProvidersChange: (ids: number[]) => void;
		onFilterByProvidersChange: (active: boolean) => void;
		localFilterText: string;
		onLocalFilterTextChange: (text: string) => void;
		localFilterPlaceholder?: string;
		onGenresOpen?: () => void;
		bottom?: Snippet;
	}

	let {
		locale,
		region,
		genres,
		selectedGenreIds,
		excludeGenres,
		onGenresChange,
		enabledProviderIds,
		filterByProviders,
		onEnabledProvidersChange,
		onFilterByProvidersChange,
		localFilterText,
		onLocalFilterTextChange,
		localFilterPlaceholder,
		onGenresOpen,
		bottom
	}: Props = $props();

	const uid = $props.id();
	const filterInputId = `${uid}-filter`;
	const switchInputId = `${uid}-switch`;

	let genresDialog: GenresDialog | undefined = $state();
	let providersDialog: ProvidersDialog | undefined = $state();
	let pendingAutoEnableProviders = $state(false);

	const hasProviders = $derived(enabledProviderIds.length > 0);
	const isProviderFilterActive = $derived(hasProviders && filterByProviders);
	const hasGenresActive = $derived(selectedGenreIds.length > 0);

	function handleProviderSwitch(checked: boolean) {
		if (checked && !hasProviders) {
			pendingAutoEnableProviders = true;
			providersDialog?.open({ promptEmpty: true });
			return;
		}
		onFilterByProvidersChange(checked);
	}

	function handleEnabledProvidersUpdated(nextIds: number[]) {
		onEnabledProvidersChange(nextIds);
		if (pendingAutoEnableProviders && nextIds.length > 0) {
			pendingAutoEnableProviders = false;
			onFilterByProvidersChange(true);
		} else if (nextIds.length === 0 && filterByProviders) {
			onFilterByProvidersChange(false);
		}
	}
</script>

<div class="filter-panel">
	<div class="filter-top-row">
		<button
			type="button"
			class="genres-trigger"
			class:is-active={hasGenresActive}
			onclick={() => {
				onGenresOpen?.();
				genresDialog?.open();
			}}
		>
			<span>
				{t(locale, 'genres')}
				{#if hasGenresActive}
					({excludeGenres ? `−${selectedGenreIds.length}` : selectedGenreIds.length})
				{/if}
			</span>
			<svg
				viewBox="0 0 24 24"
				width="14"
				height="14"
				fill="none"
				stroke="currentColor"
				stroke-width="2"
				stroke-linecap="round"
				stroke-linejoin="round"
				aria-hidden="true"
			>
				<path d="m9 18 6-6-6-6" />
			</svg>
		</button>

		<div class="providers-control">
			<button
				type="button"
				class="providers-btn"
				class:is-active={isProviderFilterActive}
				onclick={() => providersDialog?.open({ promptEmpty: !hasProviders })}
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
					<rect width="20" height="15" x="2" y="7" rx="2" ry="2" />
					<polyline points="17 2 12 7 7 2" />
				</svg>
				<span class="providers-btn-label">
					{t(locale, 'providers')}
					{#if hasProviders}({enabledProviderIds.length}){/if}
				</span>
			</button>

			<label for={switchInputId} class="visually-hidden">
				{t(locale, 'discoveryFilterByYourProviders')}
			</label>
			<input
				id={switchInputId}
				type="checkbox"
				role="switch"
				class="ms-switch"
				checked={isProviderFilterActive}
				onchange={(e) => {
					const target = e.currentTarget;
					if (target.checked && !hasProviders) {
						target.checked = false;
						handleProviderSwitch(true);
						return;
					}
					handleProviderSwitch(target.checked);
				}}
			/>
		</div>
	</div>

	<search class="local-search-row">
		<label for={filterInputId} class="visually-hidden">
			{localFilterPlaceholder || t(locale, 'searchTitle')}
		</label>
		<input
			id={filterInputId}
			type="search"
			class="local-search-input"
			placeholder={localFilterPlaceholder || t(locale, 'searchTitle')}
			value={localFilterText}
			oninput={(e) => onLocalFilterTextChange(e.currentTarget.value)}
			autocorrect="off"
			autocapitalize="none"
			spellcheck="false"
		/>
	</search>

	{#if bottom}
		<div class="filter-bottom-row">
			{@render bottom()}
		</div>
	{/if}
</div>

<GenresDialog
	bind:this={genresDialog}
	{locale}
	{genres}
	{selectedGenreIds}
	{excludeGenres}
	onChange={onGenresChange}
/>

<ProvidersDialog
	bind:this={providersDialog}
	{locale}
	{region}
	enabledIds={enabledProviderIds}
	onChange={handleEnabledProvidersUpdated}
/>

<style>
	.filter-panel {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding: var(--space-sm);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.filter-top-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
		flex-wrap: wrap;
	}

	.genres-trigger {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
		min-height: 34px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-text);
		background-color: var(--color-control-panel-bg);
		color: var(--color-text);
		font-size: var(--text-body-md);
		cursor: pointer;
	}

	.genres-trigger.is-active {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
		color: var(--color-on-primary);
		font-weight: 600;
	}

	.providers-control {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
	}

	.providers-btn {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		min-height: 34px;
		padding: var(--space-xs) var(--space-sm);
		border-radius: var(--radius-sm);
		border: 1px solid transparent;
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.providers-btn:hover {
		border-color: var(--color-outline);
		background-color: var(--color-surface);
	}

	.providers-btn.is-active {
		color: var(--color-primary);
		font-weight: 600;
	}

	.local-search-row {
		width: 100%;
	}

	.local-search-input {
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

	.local-search-input::placeholder {
		color: var(--color-text-muted);
	}

	.ms-switch {
		appearance: none;
		position: relative;
		inline-size: 42px;
		block-size: 24px;
		margin: 0;
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		cursor: pointer;
		flex-shrink: 0;
		transition: background-color 150ms ease, border-color 150ms ease;
	}

	.ms-switch::before {
		content: '';
		position: absolute;
		inset-block-start: 2px;
		inset-inline-start: 2px;
		inline-size: 18px;
		block-size: 18px;
		border-radius: var(--radius-full);
		background-color: var(--color-text-muted);
		transition: transform 150ms ease, background-color 150ms ease;
	}

	.ms-switch:checked {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.ms-switch:checked::before {
		transform: translateX(18px);
		background-color: var(--color-on-primary);
	}
</style>
