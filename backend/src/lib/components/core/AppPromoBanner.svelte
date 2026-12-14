<script lang="ts">
	import { GOOGLE_PLAY_URL, LOGO_ICON_ASSET } from '$lib/constants/urls';
	import { tw, type SupportedLocale } from '$lib/i18n';
	import GooglePlayIcon from './GooglePlayIcon.svelte';

	interface Props {
		locale: SupportedLocale;
		compact?: boolean;
	}

	let { locale, compact = false }: Props = $props();
</script>

<aside
	class="promo-banner"
	class:is-compact={compact}
	aria-label={tw(locale, 'appBannerTitle')}
>
	<div class="promo-info">
		<img
			src={LOGO_ICON_ASSET}
			alt=""
			width={compact ? 28 : 40}
			height={compact ? 28 : 40}
			class="promo-icon"
		/>
		<div class="promo-copy">
			<p class="promo-title">{tw(locale, 'appBannerTitle')}</p>
		</div>
	</div>

	<a
		class="promo-cta"
		href={GOOGLE_PLAY_URL}
		target="_blank"
		rel="noopener noreferrer"
	>
		<GooglePlayIcon size={compact ? 15 : 18} />
		<span>{tw(locale, 'getItOnGooglePlay')}</span>
	</a>
</aside>

<style>
	.promo-banner {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		flex-wrap: wrap;
		padding: var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
	}

	.promo-banner.is-compact {
		gap: var(--space-sm);
		padding: var(--space-sm) var(--space-md);
		background-color: var(--color-surface-low);
	}

	.promo-info {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		min-width: 0;
		flex: 1 1 260px;
	}

	.promo-banner.is-compact .promo-info {
		gap: var(--space-sm);
		flex: 1 1 200px;
	}

	.promo-icon {
		border-radius: var(--radius-sm);
		flex-shrink: 0;
	}

	.promo-banner.is-compact .promo-icon {
		border-radius: var(--radius-xs);
	}

	.promo-copy {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		min-inline-size: 0;
	}

	.promo-title {
		font-weight: 700;
		font-size: var(--text-title-sm);
		color: var(--color-text);
	}

	.promo-banner.is-compact .promo-title {
		font-weight: 500;
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.promo-cta {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-height: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-sm);
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-weight: 700;
		font-size: var(--text-body-sm);
		white-space: nowrap;
	}

	.promo-cta:hover {
		background-color: var(--color-primary-hover);
	}

	.promo-banner.is-compact .promo-cta {
		gap: var(--space-xs);
		min-height: 32px;
		padding: var(--space-xs) var(--space-md);
		background-color: transparent;
		border: 1px solid var(--color-outline);
		color: var(--color-text);
		font-weight: 600;
	}

	.promo-banner.is-compact .promo-cta:hover {
		border-color: var(--color-primary);
		color: var(--color-primary);
		background-color: var(--color-surface);
	}
</style>
