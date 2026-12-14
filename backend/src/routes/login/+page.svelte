<script lang="ts">
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import {
		GOOGLE_LOGO_ASSET,
		PRIVACY_POLICY_PATH,
		TERMS_OF_SERVICE_PATH
	} from '$lib/constants/urls';
	import { t } from '$lib/i18n';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();
	let submitting = $state(false);
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<section class="login-page" aria-labelledby="login-heading">
	<div class="login-box">
		<h1 id="login-heading" class="visually-hidden">{t(data.locale, 'loginTitle')}</h1>

		<p class="login-subtitle">{t(data.locale, 'loginSubtitle')}</p>

		{#if data.authError}
			<p class="login-error" role="alert">{t(data.locale, 'errorMessageGeneric')}</p>
		{/if}

		<form
			method="POST"
			action={`/auth/login?next=${encodeURIComponent(data.next)}`}
			onsubmit={() => {
				submitting = true;
			}}
		>
			<button type="submit" class="google-btn" disabled={submitting}>
				{#if submitting}
					<span class="btn-spinner" aria-hidden="true"></span>
				{:else}
					<img src={GOOGLE_LOGO_ASSET} alt="" width="18" height="18" class="google-icon" />
				{/if}
				<span>{t(data.locale, 'googleSignInButton')}</span>
			</button>
		</form>

		<p class="consent-copy">
			{t(data.locale, 'loginConsentText')}<a class="consent-link" href={PRIVACY_POLICY_PATH}
				>{t(data.locale, 'privacyDisclaimer')}</a
			>{t(data.locale, 'andThe')}<a class="consent-link" href={TERMS_OF_SERVICE_PATH}
				>{t(data.locale, 'termsOfService')}</a
			>.
		</p>
	</div>
</section>

<style>
	.login-page {
		display: flex;
		align-items: center;
		justify-content: center;
		min-block-size: calc(100dvh - var(--site-header-height) - 72px);
		padding: var(--space-xl);
		box-sizing: border-box;
	}

	.login-box {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-xl);
		inline-size: 100%;
		max-inline-size: 380px;
		padding: var(--space-xl);
		text-align: center;
	}

	.login-subtitle {
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
		line-height: 1.5;
	}

	.login-error {
		inline-size: 100%;
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-error);
		background-color: color-mix(in srgb, var(--color-error) 14%, var(--color-surface));
		color: var(--color-text);
		font-size: var(--text-body-sm);
	}

	.google-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-block-size: 42px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: transparent;
		color: var(--color-primary);
		font-size: var(--text-body-md);
		font-weight: 600;
		cursor: pointer;
		transition:
			background-color 150ms ease,
			border-color 150ms ease;
	}

	.google-btn:hover:not(:disabled) {
		background-color: var(--color-surface);
		border-color: var(--color-primary);
	}

	.google-btn:disabled {
		opacity: 0.7;
		cursor: wait;
	}

	.google-icon {
		flex-shrink: 0;
	}

	.btn-spinner {
		inline-size: 18px;
		block-size: 18px;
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

	.consent-copy {
		padding-inline: var(--space-lg);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		line-height: 1.55;
	}

	.consent-link {
		color: var(--color-text);
		text-decoration: underline;
	}

	.consent-link:hover {
		color: var(--color-primary);
	}
</style>
