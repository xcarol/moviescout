<script lang="ts">
	import type { Snippet } from 'svelte';

	interface Props {
		isActive: boolean;
		isCompleted: boolean;
		pendingText: string;
		activeText: string;
		completedText: string;
		children?: Snippet;
	}

	let {
		isActive,
		isCompleted,
		pendingText,
		activeText,
		completedText,
		children
	}: Props = $props();

	const labelText = $derived(
		isCompleted ? completedText : isActive ? activeText : pendingText
	);
</script>

<div class="step-tile" class:is-active={isActive} class:is-completed={isCompleted}>
	<div class="step-leading">
		{#if isCompleted}
			<svg
				class="step-icon is-done"
				viewBox="0 0 24 24"
				width="22"
				height="22"
				fill="currentColor"
				aria-hidden="true"
			>
				<path
					d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"
				/>
			</svg>
		{:else if isActive}
			<progress class="loading-spinner" aria-label={activeText}></progress>
		{:else}
			<svg
				class="step-icon is-pending"
				viewBox="0 0 24 24"
				width="22"
				height="22"
				fill="none"
				stroke="currentColor"
				stroke-width="2"
				aria-hidden="true"
			>
				<circle cx="12" cy="12" r="9" />
			</svg>
		{/if}
	</div>

	<div class="step-content">
		<span class="step-title">{labelText}</span>
		{#if children}
			<div class="step-subtitle">
				{@render children()}
			</div>
		{/if}
	</div>
</div>

<style>
	.step-tile {
		display: flex;
		align-items: flex-start;
		gap: var(--space-lg);
		padding: var(--space-md) var(--space-lg);
		min-block-size: 48px;
	}

	.step-leading {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 24px;
		block-size: 24px;
		flex-shrink: 0;
		margin-block-start: var(--space-xxs);
	}

	.step-icon.is-done {
		color: var(--color-primary);
	}

	.step-icon.is-pending {
		color: color-mix(in srgb, var(--color-text-muted) 55%, transparent);
	}

	.step-content {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.step-title {
		font-size: var(--text-body-md);
		color: color-mix(in srgb, var(--color-text-muted) 65%, transparent);
		font-weight: 400;
		line-height: 1.4;
	}

	.step-tile.is-active .step-title {
		color: var(--color-primary);
		font-weight: 700;
	}

	.step-tile.is-completed .step-title {
		color: var(--color-text);
		font-weight: 400;
	}

	.step-subtitle {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
	}

	progress.loading-spinner:indeterminate::-webkit-progress-bar {
		display: none;
		background: none;
	}

	progress.loading-spinner:indeterminate::-webkit-progress-value {
		display: none;
		background: none;
	}

	progress.loading-spinner:indeterminate::-moz-progress-bar {
		display: none;
		background: none;
	}

	progress.loading-spinner:indeterminate {
		--_from: calc(90deg + var(--arc-start, 0deg));
		--_to: calc(90deg + var(--arc-end, 158deg));
		--size: 20px;
		--thickness: 2.5px;
		--spinner-color: var(--color-primary);
		--track-color: color-mix(in srgb, var(--color-primary) 20%, transparent);
		--spinner-duration: 1.5s;
		--_used-spinner-duration: var(--spinner-duration);

		position: relative;
		inline-size: var(--size);
		block-size: var(--size);
		border-radius: var(--radius-full);
		appearance: none;
		border: 0 solid transparent;
		background: conic-gradient(
				from var(--_from),
				var(--spinner-color) calc(var(--_to) - var(--_from)),
				transparent 0
			)
			var(--track-color);
		animation:
			ms-progress-spin var(--_used-spinner-duration) linear infinite
			var(--progress-dash-animation, );
	}

	@supports (background-clip: border-area) {
		progress.loading-spinner:indeterminate {
			background-clip: border-area;
			border: var(--thickness) solid transparent;
			background-origin: border-box;
		}
	}

	@supports not (background-clip: border-area) {
		progress.loading-spinner:indeterminate {
			--clip-boundary: calc(100% - var(--thickness));
			mask-image: radial-gradient(
				farthest-side,
				transparent var(--clip-boundary),
				black var(--clip-boundary)
			);
			border: 0;
		}
	}

	@media (forced-colors: active) {
		progress.loading-spinner:indeterminate {
			forced-color-adjust: none;
			--spinner-color: CanvasText;
			--track-color: Canvas;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		progress.loading-spinner:indeterminate {
			--_used-spinner-duration: 6s;
			--progress-dash-animation: ;
			--arc-end: 158deg;
		}
	}

	@keyframes -global-ms-progress-spin {
		to {
			rotate: 1turn;
		}
	}

	@keyframes -global-ms-progress-dash {
		from {
			--arc-start: 0deg;
			--arc-end: 3deg;
		}
		50% {
			--arc-start: 100deg;
			--arc-end: 358deg;
		}
		to {
			--arc-start: 360deg;
			--arc-end: 363deg;
		}
	}
</style>
