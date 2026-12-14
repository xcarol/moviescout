<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';
	import type { RatingFilterMode } from '$lib/types/user';

	interface Props {
		locale: SupportedLocale;
		value: RatingFilterMode;
		onChange: (next: RatingFilterMode) => void;
	}

	let { locale, value, onChange }: Props = $props();

	const tabs = $derived<Array<{ mode: RatingFilterMode; label: string }>>([
		{ mode: 'all', label: t(locale, 'titles') },
		{ mode: 'rated', label: t(locale, 'ratedOnly') },
		{ mode: 'seen', label: t(locale, 'seenOnly') },
		{ mode: 'following', label: t(locale, 'followingOnly') }
	]);

	function handleKeydown(event: KeyboardEvent, index: number) {
		let nextIndex = -1;
		if (event.key === 'ArrowRight') {
			nextIndex = (index + 1) % tabs.length;
		} else if (event.key === 'ArrowLeft') {
			nextIndex = (index - 1 + tabs.length) % tabs.length;
		} else if (event.key === 'Home') {
			nextIndex = 0;
		} else if (event.key === 'End') {
			nextIndex = tabs.length - 1;
		}

		if (nextIndex !== -1) {
			event.preventDefault();
			const targetMode = tabs[nextIndex].mode;
			onChange(targetMode);
			const container = event.currentTarget instanceof HTMLElement ? event.currentTarget.parentElement : null;
			const buttons = container?.querySelectorAll<HTMLButtonElement>('[role="tab"]');
			buttons?.[nextIndex]?.focus();
		}
	}
</script>

<div class="rating-filter-tabs" role="tablist" aria-label={t(locale, 'rateslistTitle')}>
	{#each tabs as tab, idx (tab.mode)}
		{@const isSelected = value === tab.mode}
		<button
			type="button"
			role="tab"
			class="filter-tab"
			aria-selected={isSelected}
			aria-label={tab.label}
			title={tab.label}
			tabindex={isSelected ? 0 : -1}
			onclick={() => onChange(tab.mode)}
			onkeydown={(e) => handleKeydown(e, idx)}
		>
			{#if tab.mode === 'all'}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M18.6 6.62c-1.44 0-2.8.56-3.77 1.53L12 10.66 10.48 12h.01L7.8 14.39c-.64.64-1.49.99-2.4.99-1.87 0-3.39-1.51-3.39-3.38S3.53 8.62 5.4 8.62c.91 0 1.76.35 2.44 1.03l1.13 1 1.51-1.34L9.22 8.2C8.2 7.18 6.84 6.62 5.4 6.62 2.42 6.62 0 9.04 0 12s2.42 5.38 5.4 5.38c1.44 0 2.8-.56 3.77-1.53l2.83-2.5.01.01L13.52 12h-.01l2.69-2.39c.64-.64 1.49-.99 2.4-.99 1.87 0 3.39 1.51 3.39 3.38s-1.52 3.38-3.39 3.38c-.9 0-1.76-.35-2.44-1.03l-1.14-1.01-1.51 1.34 1.27 1.12c1.02 1.01 2.37 1.57 3.82 1.57 2.98 0 5.4-2.41 5.4-5.38s-2.42-5.37-5.4-5.37z"
					/>
				</svg>
			{:else if tab.mode === 'rated'}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
					/>
				</svg>
			{:else if tab.mode === 'seen'}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path d="m19.77 5.03 1.4 1.4L8.43 19.17l-5.6-5.6 1.4-1.4 4.2 4.2L19.77 5.03m0-2.83L8.43 13.54l-4.2-4.2L0 13.57 8.43 22 24 6.43 19.77 2.2z" />
				</svg>
			{:else}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M7.58 4.08 6.15 2.65C3.75 4.48 2.17 7.3 2.03 10.5h2c.15-2.65 1.51-4.97 3.55-6.42zm12.39 6.42h2c-.15-3.2-1.73-6.02-4.12-7.85l-1.42 1.43c2.02 1.45 3.39 3.77 3.54 6.42zM18 11c0-3.07-1.64-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68C7.63 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2v-5zm-6 11c.14 0 .27-.01.4-.04.65-.14 1.18-.58 1.44-1.18.1-.24.15-.5.15-.78h-4c.01 1.1.9 2 2.01 2z"
					/>
				</svg>
			{/if}
		</button>
	{/each}
</div>

<style>
	.rating-filter-tabs {
		display: inline-grid;
		grid-template-columns: repeat(4, 1fr);
		inline-size: 164px;
		block-size: 38px;
		padding-block: var(--space-xxs);
		border-radius: var(--radius-sm);
		background-color: var(--color-control-panel-bg);
	}

	.filter-tab {
		position: relative;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		padding: 0;
		border: none;
		background: transparent;
		color: var(--color-text-subtle);
		cursor: pointer;
		transition: color 150ms ease;
	}

	.filter-tab:hover {
		color: var(--color-text);
	}

	.filter-tab[aria-selected='true'] {
		color: var(--color-primary);
	}

	.filter-tab[aria-selected='true']::after {
		content: '';
		position: absolute;
		inset: auto 6px 0;
		border-block-end: 3px solid var(--color-primary);
		border-radius: var(--radius-full);
	}
</style>
