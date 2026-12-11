<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, type SupportedLocale } from '$lib/i18n';
	import type { CollectionCardItem } from '$lib/types/tmdb';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		collection: CollectionCardItem;
		locale: SupportedLocale;
		lazy?: boolean;
	}

	let { collection, locale, lazy = true }: Props = $props();
</script>

<a class="collection-card-link" href={`/collection/${collection.id}`}>
	<article class="collection-card">
		<div class="card-poster">
			<PosterImage
				path={collection.posterPath}
				fallbackType="movie"
				alt={collection.name}
				size={TMDB_IMAGE_SIZE.w300}
				radius="var(--radius-card)"
				fillHeight={true}
				{lazy}
			/>
		</div>

		<div class="card-body">
			<h3 class="card-name">{collection.name}</h3>

			<p class="card-overview">
				{collection.overview || t(locale, 'collection')}
			</p>
		</div>
	</article>
</a>

<style>
	.collection-card-link {
		display: block;
		min-inline-size: 0;
	}

	.collection-card {
		display: flex;
		align-items: stretch;
		min-block-size: var(--card-height);
		block-size: 100%;
		border-radius: var(--radius-card);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
		transition: border-color 150ms ease, background-color 150ms ease;
		overflow: clip;
	}

	.collection-card-link:hover .collection-card {
		border-color: var(--color-primary);
		background-color: var(--color-surface-secondary);
	}

	.card-poster {
		box-sizing: border-box;
		inline-size: var(--card-poster-width);
		flex-shrink: 0;
		padding-block: var(--space-xxs);
		display: flex;
	}

	.card-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding: var(--space-sm) var(--space-md);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.card-name {
		font-size: var(--text-title-md);
		font-weight: 700;
		line-height: 1.25;
		color: var(--color-text);
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: clip;
	}

	.card-overview {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		line-height: 1.45;
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		overflow: clip;
	}

	@media (max-width: 600px) {
		.collection-card {
			border: none;
		}
	}
</style>
