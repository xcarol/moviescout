<script lang="ts">
	import { browser } from '$app/environment';
	import { PRIVACY_POLICY_PATH } from '$lib/constants/urls';
	import { tw, type SupportedLocale } from '$lib/i18n';
	import {
		acceptAnalytics,
		declineAnalytics,
		hasAnalyticsConfigured,
		isConsentBannerOpen
	} from '$lib/utils/analytics.svelte';

	interface Props {
		locale: SupportedLocale;
		hasBottomNav?: boolean;
	}

	let { locale, hasBottomNav = false }: Props = $props();

	const uid = $props.id();
	const msgId = `${uid}-privacy-msg`;

	let bannerEl: HTMLElement | undefined = $state();
	const isOpen = $derived(hasAnalyticsConfigured() && isConsentBannerOpen());

	$effect(() => {
		if (!browser || !bannerEl) return;
		if (isOpen) {
			if (typeof bannerEl.showPopover === 'function') {
				try {
					if (!bannerEl.matches(':popover-open')) {
						bannerEl.showPopover();
					}
				} catch {
					// Fallback renders fixed positioning without top-layer promotion.
				}
			}
		} else if (typeof bannerEl.hidePopover === 'function') {
			try {
				if (bannerEl.matches(':popover-open')) {
					bannerEl.hidePopover();
				}
			} catch {
				// Ignore when already closed.
			}
		}
	});
</script>

<aside
	bind:this={bannerEl}
	popover="manual"
	class="ms-privacy-popover"
	class:has-bottom-nav={hasBottomNav}
	class:is-visible={isOpen}
	hidden={!isOpen ? true : undefined}
	aria-labelledby={msgId}
>
	{#if isOpen}
		<div class="ms-privacy-card">
			<p id={msgId} class="ms-privacy-text">
				{tw(locale, 'analyticsConsentMessage')}{' '}
				<a class="ms-privacy-link" href={PRIVACY_POLICY_PATH}>{tw(locale, 'privacyPolicy')}</a>
			</p>

			<div class="ms-privacy-actions">
				<button type="button" class="btn-decline" onclick={declineAnalytics}>
					{tw(locale, 'analyticsConsentDecline')}
				</button>
				<button type="button" class="btn-accept" onclick={acceptAnalytics}>
					{tw(locale, 'analyticsConsentAccept')}
				</button>
			</div>
		</div>
	{/if}
</aside>

<style>
	.ms-privacy-popover {
		position: fixed;
		inset: auto var(--space-md) calc(var(--bottom-nav-offset, 0px) + var(--space-md))
			var(--space-md);
		z-index: 55;
		margin-block: 0;
		margin-inline: auto;
		padding: 0;
		inline-size: min(var(--max-content-width), calc(100dvw - var(--space-xl)));
		border: none;
		background: transparent;
		color: var(--color-text);
		overflow: visible;
	}

	.ms-privacy-popover:not(:is(:popover-open, :global(.\:popover-open))):not(.is-visible) {
		display: none;
	}

	.ms-privacy-card {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		padding: var(--space-md) var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: var(--color-surface-elevated);
		border: 1px solid var(--color-border);
		box-shadow: 0 8px 24px rgba(0, 0, 0, 0.5);
	}

	.ms-privacy-text {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		line-height: 1.45;
	}

	.ms-privacy-link {
		color: var(--color-text);
		text-decoration: underline;
	}

	.ms-privacy-link:hover {
		color: var(--color-primary);
	}

	.ms-privacy-actions {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		flex-shrink: 0;
	}

	.btn-decline,
	.btn-accept {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-height: 36px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-sm);
		font-size: var(--text-body-sm);
		font-weight: 600;
		white-space: nowrap;
		cursor: pointer;
	}

	.btn-decline {
		background-color: transparent;
		border: 1px solid var(--color-outline);
		color: var(--color-text);
	}

	.btn-decline:hover {
		border-color: var(--color-primary);
	}

	.btn-accept {
		background-color: var(--color-primary);
		border: 1px solid var(--color-primary);
		color: var(--color-on-primary);
		font-weight: 700;
	}

	.btn-accept:hover {
		background-color: var(--color-primary-hover);
		border-color: var(--color-primary-hover);
	}

	@media (max-width: 600px) {
		.ms-privacy-popover {
			inset-inline: var(--space-sm);
			inset-block-end: calc(var(--bottom-nav-offset, 0px) + var(--space-sm));
			inline-size: calc(100dvw - var(--space-md));
		}

		.ms-privacy-popover.has-bottom-nav {
			--bottom-nav-offset: calc(56px + env(safe-area-inset-bottom, 0px));
		}

		.ms-privacy-card {
			flex-direction: column;
			align-items: stretch;
			gap: var(--space-sm);
			padding: var(--space-md);
		}

		.ms-privacy-actions {
			justify-content: flex-end;
		}
	}
</style>
