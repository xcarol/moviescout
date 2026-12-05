<script lang="ts">
	import {
		DEFAULT_DISCOVERY_OPTIONS,
		DISCOVERY_DURATION_LABEL_KEYS,
		DISCOVERY_DURATIONS,
		DISCOVERY_EPOCH_LABEL_KEYS,
		DISCOVERY_EPOCHS,
		DISCOVERY_MODE_LABEL_KEYS,
		DISCOVERY_MODES,
		DISCOVERY_THEME_DEFINITIONS,
		DISCOVERY_THEMES
	} from '$lib/constants/discovery';
	import { t, type SupportedLocale } from '$lib/i18n';
	import type {
		DiscoveryDuration,
		DiscoveryEpoch,
		DiscoveryMode,
		DiscoveryOptions,
		DiscoveryTheme
	} from '$lib/types/tmdb';
	import AppSelect, { type SelectOption } from '../core/AppSelect.svelte';
	import ProvidersDialog from '../core/ProvidersDialog.svelte';

	interface Props {
		locale: SupportedLocale;
		region: string;
		options: DiscoveryOptions;
		enabledProviderIds: number[];
		anyFilterActive: boolean;
		onOptionsChange: (next: DiscoveryOptions) => void;
		onEnabledProvidersChange: (ids: number[]) => void;
	}

	let {
		locale,
		region,
		options,
		enabledProviderIds,
		anyFilterActive,
		onOptionsChange,
		onEnabledProvidersChange
	}: Props = $props();

	const uid = $props.id();
	const themeSelectId = `${uid}-theme`;
	const modeSelectId = `${uid}-mode`;
	const epochSelectId = `${uid}-epoch`;
	const durationSelectId = `${uid}-duration`;
	const switchInputId = `${uid}-switch`;

	let providersDialog: ProvidersDialog | undefined = $state();
	let pendingAutoEnableProviders = $state(false);

	const hasProviders = $derived(enabledProviderIds.length > 0);
	const isProvidersActive = $derived(hasProviders && options.filterByProviders);

	const themeSelectOptions = $derived<SelectOption[]>(
		DISCOVERY_THEMES.map((theme) => {
			const def = DISCOVERY_THEME_DEFINITIONS[theme];
			return { value: theme, label: `${def.emoji} ${t(locale, def.labelKey)}` };
		})
	);

	const modeSelectOptions = $derived<SelectOption[]>(
		DISCOVERY_MODES.map((mode) => ({
			value: mode,
			label: t(locale, DISCOVERY_MODE_LABEL_KEYS[mode])
		}))
	);

	const epochSelectOptions = $derived<SelectOption[]>(
		DISCOVERY_EPOCHS.map((epoch) => ({
			value: epoch,
			label: t(locale, DISCOVERY_EPOCH_LABEL_KEYS[epoch])
		}))
	);

	const durationSelectOptions = $derived<SelectOption[]>(
		DISCOVERY_DURATIONS.map((duration) => ({
			value: duration,
			label: t(locale, DISCOVERY_DURATION_LABEL_KEYS[duration])
		}))
	);

	function handleProviderToggle(checked: boolean) {
		if (checked && !hasProviders) {
			pendingAutoEnableProviders = true;
			providersDialog?.open({ promptEmpty: true });
			return;
		}
		onOptionsChange({ ...options, filterByProviders: checked });
	}

	function handleProvidersUpdated(nextIds: number[]) {
		onEnabledProvidersChange(nextIds);
		if (pendingAutoEnableProviders && nextIds.length > 0) {
			pendingAutoEnableProviders = false;
			onOptionsChange({ ...options, filterByProviders: true });
		} else if (nextIds.length === 0 && options.filterByProviders) {
			onOptionsChange({ ...options, filterByProviders: false });
		} else if (options.filterByProviders) {
			onOptionsChange({ ...options });
		}
	}
</script>

<div class="discovery-panel">
	<div class="panel-top-row">
		<button
			type="button"
			class="reset-btn"
			class:is-active={anyFilterActive}
			disabled={!anyFilterActive}
			aria-label={t(locale, 'discoveryResetFilters')}
			onclick={() => onOptionsChange({ ...DEFAULT_DISCOVERY_OPTIONS })}
		>
			{#if anyFilterActive}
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
			<span class="reset-label">{t(locale, 'discoveryResetFilters')}</span>
		</button>

		<div class="providers-control">
			<button
				type="button"
				class="providers-btn"
				class:is-active={isProvidersActive}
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
				<span>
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
				checked={isProvidersActive}
				onchange={(e) => {
					const target = e.currentTarget;
					if (target.checked && !hasProviders) {
						target.checked = false;
						handleProviderToggle(true);
						return;
					}
					handleProviderToggle(target.checked);
				}}
			/>
		</div>
	</div>

	<div class="selectors-grid">
		<div class="select-cell">
			<label for={themeSelectId} class="visually-hidden">
				{t(locale, 'discoveryThemeAny')}
			</label>
			<AppSelect
				id={themeSelectId}
				name="theme"
				variant="control"
				expanded
				active={options.theme !== 'any'}
				value={options.theme}
				options={themeSelectOptions}
				onChange={(val) =>
					onOptionsChange({
						...options,
						theme: val as DiscoveryTheme
					})}
			/>
		</div>

		<div class="select-cell">
			<label for={modeSelectId} class="visually-hidden">
				{t(locale, 'discoveryModeForYou')}
			</label>
			<AppSelect
				id={modeSelectId}
				name="mode"
				variant="control"
				expanded
				active={options.mode !== 'forYou'}
				value={options.mode}
				options={modeSelectOptions}
				onChange={(val) =>
					onOptionsChange({
						...options,
						mode: val as DiscoveryMode
					})}
			/>
		</div>

		<div class="select-cell">
			<label for={epochSelectId} class="visually-hidden">
				{t(locale, 'discoveryEpochAll')}
			</label>
			<AppSelect
				id={epochSelectId}
				name="epoch"
				variant="control"
				expanded
				active={options.epoch !== 'all'}
				value={options.epoch}
				options={epochSelectOptions}
				onChange={(val) =>
					onOptionsChange({
						...options,
						epoch: val as DiscoveryEpoch
					})}
			/>
		</div>

		<div class="select-cell">
			<label for={durationSelectId} class="visually-hidden">
				{t(locale, 'discoveryDurationAny')}
			</label>
			<AppSelect
				id={durationSelectId}
				name="duration"
				variant="control"
				expanded
				active={options.duration !== 'any'}
				value={options.duration}
				options={durationSelectOptions}
				onChange={(val) =>
					onOptionsChange({
						...options,
						duration: val as DiscoveryDuration
					})}
			/>
		</div>
	</div>
</div>

<ProvidersDialog
	bind:this={providersDialog}
	{locale}
	{region}
	enabledIds={enabledProviderIds}
	onChange={handleProvidersUpdated}
/>

<style>
	.discovery-panel {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding: var(--space-xs) var(--space-sm) var(--space-sm);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.panel-top-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
		flex-wrap: wrap;
	}

	.reset-btn {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		min-height: 34px;
		padding: var(--space-xs) var(--space-sm);
		border-radius: var(--radius-sm);
		border: 1px solid transparent;
		background: transparent;
		color: var(--color-text-subtle);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.reset-btn.is-active {
		color: var(--color-primary);
		font-weight: 600;
	}

	.reset-btn.is-active:hover {
		background-color: var(--color-surface);
		border-color: var(--color-outline);
	}

	.reset-btn:disabled {
		opacity: 0.45;
		cursor: default;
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

	.selectors-grid {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: var(--space-sm);
	}

	.select-cell {
		min-inline-size: 0;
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

	@media (max-width: 480px) {
		.reset-label {
			display: none;
		}
	}
</style>
