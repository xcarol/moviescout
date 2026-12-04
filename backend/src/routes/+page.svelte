<script lang="ts">
	import GooglePlayIcon from '$lib/components/core/GooglePlayIcon.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import { APP_NAME } from '$lib/constants/app';
	import {
		featureGraphicAssetPath,
		GITHUB_REPO_URL,
		GOOGLE_PLAY_URL
	} from '$lib/constants/urls';
	import { t, tw } from '$lib/i18n';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	const quickSearchId = $props.id();

	const features = $derived([
		{
			title: tw(data.locale, 'landingFeatureAvailabilityTitle'),
			desc: tw(data.locale, 'landingFeatureAvailabilityDesc')
		},
		{
			title: tw(data.locale, 'landingFeatureNotificationsTitle'),
			desc: tw(data.locale, 'landingFeatureNotificationsDesc')
		},
		{
			title: tw(data.locale, 'landingFeatureOrganizeTitle'),
			desc: tw(data.locale, 'landingFeatureOrganizeDesc')
		},
		{
			title: tw(data.locale, 'landingFeatureDetailsTitle'),
			desc: tw(data.locale, 'landingFeatureDetailsDesc')
		}
	]);
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	jsonLd={data.seo.jsonLd}
/>

<section class="landing content-container">
	<div class="hero-card">
		<img
			src={featureGraphicAssetPath(data.locale)}
			alt={APP_NAME}
			class="hero-image"
			fetchpriority="high"
		/>
	</div>

	<div class="hero-copy">
		<h1 class="motto">{tw(data.locale, 'landingMotto')}</h1>
		<p class="subtitle">{tw(data.locale, 'landingSubtitle')}</p>

		<search class="hero-search">
			<form action="/search" method="GET" class="quick-search-form">
				<label for={quickSearchId} class="visually-hidden">
					{t(data.locale, 'searchTitle')}
				</label>
				<input
					id={quickSearchId}
					type="search"
					name="q"
					class="quick-search-input"
					placeholder={t(data.locale, 'searchBarHint')}
					autocorrect="off"
					autocapitalize="none"
					spellcheck="false"
					enterkeyhint="search"
				/>
				<button type="submit" class="quick-search-submit">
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
						<circle cx="11" cy="11" r="8" />
						<path d="m21 21-4.3-4.3" />
					</svg>
					<span>{t(data.locale, 'searchTitle')}</span>
				</button>
			</form>
		</search>

		<div class="cta-row">
			<a class="btn-primary" href="/discover">
				<svg
					viewBox="0 0 24 24"
					width="20"
					height="20"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					aria-hidden="true"
				>
					<circle cx="12" cy="12" r="10" />
					<polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76" />
				</svg>
				<span>{tw(data.locale, 'exploreCatalogCta')}</span>
			</a>

			<a
				class="btn-secondary"
				href={GOOGLE_PLAY_URL}
				target="_blank"
				rel="noopener noreferrer"
			>
				<GooglePlayIcon />
				<span>{tw(data.locale, 'getItOnGooglePlay')}</span>
			</a>

			<a
				class="btn-secondary"
				href={GITHUB_REPO_URL}
				target="_blank"
				rel="noopener noreferrer"
			>
				<svg viewBox="0 0 98 96" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						fill-rule="evenodd"
						clip-rule="evenodd"
						d="M48.854 0C21.839 0 0 22 0 49.217c0 21.756 13.993 40.172 33.405 46.69 2.427.49 3.316-1.059 3.316-2.362 0-1.141-.08-5.052-.08-9.127-13.59 2.934-16.42-5.867-16.42-5.867-2.184-5.704-5.42-7.17-5.42-7.17-4.448-3.015.324-3.015.324-3.015 4.934.326 7.523 5.052 7.523 5.052 4.367 7.496 11.404 5.378 14.235 4.074.404-3.178 1.699-5.378 3.074-6.6-10.839-1.141-22.243-5.378-22.243-24.283 0-5.378 1.94-9.778 5.014-13.2-.485-1.222-2.184-6.275.486-13.038 0 0 4.125-1.304 13.426 5.052a46.97 46.97 0 0 1 12.214-1.63c4.125 0 8.33.571 12.213 1.63 9.302-6.356 13.427-5.052 13.427-5.052 2.67 6.763.97 11.816.485 13.038 3.155 3.422 5.015 7.822 5.015 13.2 0 18.905-11.404 23.06-22.324 24.283 1.78 1.548 3.316 4.481 3.316 9.126 0 6.6-.08 11.897-.08 13.526 0 1.304.89 2.853 3.316 2.364 19.412-6.52 33.405-24.935 33.405-46.691C97.707 22 75.868 0 48.854 0z"
					/>
				</svg>
				<span>{tw(data.locale, 'viewOnGithub')}</span>
			</a>
		</div>
	</div>

	<ul class="feature-grid">
		{#each features as feat (feat.title)}
			<li class="feature-card">
				<span class="feature-check" aria-hidden="true">&#10003;</span>
				<div>
					<h2 class="feature-title">{feat.title}</h2>
					<p class="feature-desc">{feat.desc}</p>
				</div>
			</li>
		{/each}
	</ul>
</section>

<style>
	.landing {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxl);
		padding-block: var(--space-xl);
	}

	.hero-card {
		border-radius: var(--radius-chip);
		overflow: hidden;
		border: 1px solid var(--color-border);
		background-color: var(--color-surface);
	}

	.hero-image {
		width: 100%;
		height: auto;
		display: block;
	}

	.hero-copy {
		display: flex;
		flex-direction: column;
		align-items: center;
		text-align: center;
		gap: var(--space-lg);
	}

	.motto {
		font-size: clamp(1.85rem, 4vw, 2.75rem);
		font-weight: 800;
		letter-spacing: -0.02em;
		line-height: 1.15;
	}

	.subtitle {
		max-width: 640px;
		font-size: var(--text-body-lg);
		color: var(--color-text-muted);
		line-height: 1.6;
	}

	.hero-search {
		width: 100%;
		max-width: 580px;
	}

	.quick-search-form {
		display: flex;
		align-items: stretch;
		gap: var(--space-sm);
		width: 100%;
	}

	.quick-search-input {
		flex: 1 1 auto;
		min-inline-size: 0;
		min-height: 46px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: max(1rem, var(--text-body-md));
	}

	.quick-search-input::placeholder {
		color: var(--color-text-muted);
	}

	.quick-search-input:hover {
		border-color: var(--color-primary);
	}

	.quick-search-submit {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-xs);
		min-height: 46px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-primary);
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-weight: 700;
		font-size: var(--text-body-md);
		cursor: pointer;
		flex-shrink: 0;
	}

	.quick-search-submit:hover {
		background-color: var(--color-primary-hover);
		border-color: var(--color-primary-hover);
	}

	.cta-row {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--space-md);
	}

	.btn-primary,
	.btn-secondary {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-height: 44px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-sm);
		font-weight: 700;
		font-size: var(--text-body-md);
	}

	.btn-primary {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.btn-primary:hover {
		background-color: var(--color-primary-hover);
	}

	.btn-secondary {
		background-color: var(--color-surface);
		color: var(--color-text);
		border: 1px solid var(--color-outline);
	}

	.btn-secondary:hover {
		border-color: var(--color-primary);
	}

	.feature-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: var(--space-lg);
		list-style: none;
		padding: 0;
	}

	.feature-card {
		display: flex;
		align-items: flex-start;
		gap: var(--space-md);
		padding: var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
	}

	.feature-check {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 24px;
		height: 24px;
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-weight: 800;
		flex-shrink: 0;
	}

	.feature-title {
		font-size: var(--text-title-md);
		font-weight: 700;
		margin-block-end: var(--space-xs);
	}

	.feature-desc {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	@media (max-width: 480px) {
		.quick-search-submit span {
			display: none;
		}

		.quick-search-submit {
			padding-inline: var(--space-md);
		}
	}
</style>
