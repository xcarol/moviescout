<script lang="ts">
	import { browser } from '$app/environment';
	import { tw, type SupportedLocale } from '$lib/i18n';
	import {
		dismissSnackBar,
		getCurrentSnackBar,
		getSnackBarAnnouncement,
		pauseSnackBarTimer,
		resumeSnackBarTimer
	} from '$lib/stores/snackbar.svelte';

	interface Props {
		locale: SupportedLocale;
		hasBottomNav?: boolean;
	}

	let { locale, hasBottomNav = false }: Props = $props();

	let toastEl: HTMLElement | undefined = $state();
	const snack = $derived(getCurrentSnackBar());
	const announcement = $derived(getSnackBarAnnouncement());

	$effect(() => {
		if (!browser || !toastEl) return;
		if (snack) {
			if (typeof toastEl.showPopover === 'function') {
				try {
					if (!toastEl.matches(':popover-open')) {
						toastEl.showPopover();
					}
				} catch {
					// Fallback renders fixed positioning without top-layer promotion.
				}
			}
		} else if (typeof toastEl.hidePopover === 'function') {
			try {
				if (toastEl.matches(':popover-open')) {
					toastEl.hidePopover();
				}
			} catch {
				// Ignore when already closed.
			}
		}
	});
</script>

<div class="visually-hidden" aria-live="polite" aria-atomic="true">
	{announcement}
</div>

<div class="toast-region">
	<div
		bind:this={toastEl}
		role="region"
		aria-label="Notifications"
		popover="manual"
		class="snackbar-popover"
		class:has-bottom-nav={hasBottomNav}
		class:is-visible={snack !== null}
		hidden={snack === null ? true : undefined}
		onpointerenter={pauseSnackBarTimer}
		onpointerleave={resumeSnackBarTimer}
		onfocusin={pauseSnackBarTimer}
		onfocusout={resumeSnackBarTimer}
	>
		{#if snack}
			<div class="snackbar-card">
				<p class="snackbar-message">{snack.message}</p>

				<div class="snackbar-actions">
					{#if snack.actionLabel && snack.onAction}
						<button
							type="button"
							class="snackbar-action-btn"
							onclick={() => {
								const fn = snack.onAction;
								dismissSnackBar();
								fn?.();
							}}
						>
							{snack.actionLabel}
						</button>
					{/if}

					<button
						type="button"
						class="snackbar-close-btn"
						aria-label={tw(locale, 'close')}
						onclick={dismissSnackBar}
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
				</div>
			</div>
		{/if}
	</div>
</div>

<style>
	.snackbar-popover {
		position: fixed;
		inset: auto var(--space-md) calc(var(--bottom-nav-offset, 0px) + var(--space-md))
			var(--space-md);
		z-index: 60;
		margin-block: 0;
		margin-inline: auto;
		padding: 0;
		inline-size: fit-content;
		max-inline-size: min(520px, calc(100dvw - var(--space-xl)));
		border: none;
		background: transparent;
		color: var(--color-text);
		overflow: visible;
	}

	@media (max-width: 600px) {
		.snackbar-popover.has-bottom-nav {
			--bottom-nav-offset: calc(56px + env(safe-area-inset-bottom, 0px));
		}
	}

	.snackbar-popover:not(:is(:popover-open, :global(.\:popover-open))):not(.is-visible) {
		display: none;
	}

	.snackbar-card {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		box-shadow: 0 8px 24px rgba(0, 0, 0, 0.55);
	}

	.snackbar-message {
		font-size: var(--text-body-md);
		line-height: 1.4;
		overflow-wrap: anywhere;
	}

	.snackbar-actions {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		flex-shrink: 0;
	}

	.snackbar-action-btn {
		padding: var(--space-xs) var(--space-sm);
		border-radius: var(--radius-xs);
		border: none;
		background: transparent;
		color: var(--color-primary);
		font-size: var(--text-body-sm);
		font-weight: 700;
		cursor: pointer;
		white-space: nowrap;
	}

	.snackbar-action-btn:hover {
		background-color: var(--color-surface);
	}

	.snackbar-close-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-inline-size: 28px;
		min-block-size: 28px;
		padding: var(--space-xxs);
		border-radius: var(--radius-xs);
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
	}

	.snackbar-close-btn:hover {
		color: var(--color-text);
		background-color: var(--color-surface);
	}

	@media (prefers-reduced-motion: no-preference) {
		.snackbar-popover {
			transition:
				opacity 160ms ease,
				translate 160ms ease,
				overlay 160ms ease,
				display 160ms ease;
			transition-behavior: allow-discrete;
		}

		@starting-style {
			.snackbar-popover:is(:popover-open, :global(.\:popover-open)) {
				opacity: 0;
				translate: 0 8px;
			}
		}
	}
</style>
