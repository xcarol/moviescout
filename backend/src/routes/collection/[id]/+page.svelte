<script lang="ts">
	import AppPromoBanner from '$lib/components/core/AppPromoBanner.svelte';
	import ExpandableText from '$lib/components/core/ExpandableText.svelte';
	import ImageLightboxModal from '$lib/components/core/ImageLightboxModal.svelte';
	import MediaCarousel from '$lib/components/core/MediaCarousel.svelte';
	import PosterImage from '$lib/components/core/PosterImage.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TitleChip from '$lib/components/titles/TitleChip.svelte';
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, tw } from '$lib/i18n';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();
	const collection = $derived(data.collection);
	let posterLightboxOpen = $state(false);

	const heroImages = $derived.by(() => {
		if (collection.images.length > 0) return collection.images;
		return collection.backdropPath ? [collection.backdropPath] : [];
	});
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogType="website"
	ogImage={data.seo.ogImage}
	locale={data.locale}
	jsonLd={data.seo.jsonLd}
/>

<article class="collection-page content-container">
	<div class="hero-header">
		<div class="hero-backdrop">
			<MediaCarousel
				images={heroImages}
				fallbackType="movie-backdrop"
				alt={collection.name}
				aspectRatio="16 / 9"
				size={TMDB_IMAGE_SIZE.w780}
				firstPriority="high"
				label={t(data.locale, 'gallery')}
			/>
		</div>

		<header class="collection-header">
			<div class="header-main">
				<div class="poster-col">
					{#if collection.posterPath}
						<button
							type="button"
							class="poster-trigger"
							aria-label={collection.name}
							onclick={() => (posterLightboxOpen = true)}
						>
							<PosterImage
								path={collection.posterPath}
								fallbackType="movie"
								alt={collection.name}
								size={TMDB_IMAGE_SIZE.w500}
								aspectRatio="2 / 3"
								radius="var(--radius-card)"
								priority={heroImages.length === 0 ? 'high' : 'normal'}
							/>
						</button>
					{:else}
						<PosterImage
							path={null}
							fallbackType="movie"
							alt={collection.name}
							size={TMDB_IMAGE_SIZE.w500}
							aspectRatio="2 / 3"
							radius="var(--radius-card)"
							priority={heroImages.length === 0 ? 'high' : 'normal'}
						/>
					{/if}
				</div>

				<div class="summary-col">
					<span class="type-pill">{t(data.locale, 'collection')}</span>
					<h1 class="collection-heading">{collection.name}</h1>
					<p class="count-meta">
						{tw(data.locale, 'moviesCountLabel', { count: collection.parts.length })}
					</p>
				</div>
			</div>

			{#if collection.overview}
				<ExpandableText
					text={collection.overview}
					maxLines={5}
					moreLabel={tw(data.locale, 'showMore')}
					lessLabel={tw(data.locale, 'showLess')}
				/>
			{/if}
		</header>
	</div>

	{#if collection.parts.length > 0}
		<section class="section-block" aria-labelledby="parts-heading">
			<h2 id="parts-heading" class="section-title">
				{tw(data.locale, 'collectionParts')}
			</h2>

			<div class="parts-grid">
				{#each collection.parts as part (part.id)}
					<TitleChip item={part} lazy={true} />
				{/each}
			</div>
		</section>
	{/if}

	<section class="section-block">
		<AppPromoBanner locale={data.locale} compact={Boolean(data.user)} />
	</section>
</article>

{#if collection.posterPath}
	<ImageLightboxModal
		images={[collection.posterPath]}
		alt={collection.name}
		open={posterLightboxOpen}
		onClose={() => (posterLightboxOpen = false)}
	/>
{/if}

<style>
	.collection-page {
		display: flex;
		flex-direction: column;
		gap: var(--space-xl);
		padding-block: var(--space-lg);
	}

	.hero-header {
		display: flex;
		flex-direction: column;
	}

	.collection-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
	}

	.header-main {
		display: grid;
		grid-template-columns: 148px minmax(0, 1fr);
		gap: var(--space-lg);
		padding-inline-start: var(--space-sm);
		align-items: start;
	}

	@media (max-width: 600px) {
		.header-main {
			grid-template-columns: 128px minmax(0, 1fr);
			gap: var(--space-md);
		}
	}

	.poster-col {
		position: relative;
		z-index: 3;
		margin-block-start: -28px;
		border: var(--space-xs) solid var(--color-bg);
		background-color: var(--color-bg);
	}

	.poster-trigger {
		display: block;
		width: 100%;
		padding: 0;
		margin: 0;
		border: none;
		background: transparent;
		cursor: zoom-in;
	}

	.summary-col {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding-block-start: var(--space-md);
		min-width: 0;
	}

	.type-pill {
		align-self: flex-start;
		padding: var(--space-xxs) var(--space-sm);
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-size: var(--text-body-sm);
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.04em;
	}

	.collection-heading {
		font-size: clamp(1.35rem, 2.5vw, 2rem);
		font-weight: 800;
		line-height: 1.2;
	}

	.count-meta {
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		font-weight: 600;
	}

	.section-block {
		padding-block-start: var(--space-lg);
		border-block-start: 1px solid var(--color-border);
	}

	.section-title {
		font-size: var(--text-title-md);
		font-weight: 700;
		margin-block-end: var(--space-md);
	}

	.parts-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(144px, 1fr));
		gap: var(--space-md);
	}

	.parts-grid :global(.title-chip) {
		flex: unset;
		width: 100%;
	}
</style>
