<script lang="ts">
	import { TMDB_LOGO_ASSET } from '$lib/constants/urls';
	import type { OmdbRating } from '$lib/types/tmdb';

	interface Props {
		tmdbVoteAverage: number;
		tmdbVoteCount?: number;
		omdbRatings?: OmdbRating[];
		isUnreleased?: boolean;
		notReleasedText?: string;
	}

	let {
		tmdbVoteAverage,
		tmdbVoteCount = 0,
		omdbRatings = [],
		isUnreleased = false,
		notReleasedText = ''
	}: Props = $props();

	const formattedTmdb = $derived(
		tmdbVoteAverage > 0
			? tmdbVoteAverage === 10
				? '10'
				: tmdbVoteAverage.toFixed(1)
			: null
	);

	const totalBadges = $derived((formattedTmdb ? 1 : 0) + omdbRatings.length);
</script>

{#if isUnreleased && notReleasedText}
	<p class="unreleased">{notReleasedText}</p>
{:else if totalBadges > 0}
	<div class="rating-grid" class:is-single={totalBadges === 1}>
		{#if formattedTmdb}
			<div
				class="rating-badge"
				title={tmdbVoteCount > 0 ? `TMDB (${tmdbVoteCount})` : 'The Movie Database'}
			>
				<img src={TMDB_LOGO_ASSET} alt="TMDB" width="16" height="16" />
				<span class="rating-score">{formattedTmdb}</span>
			</div>
		{/if}

		{#each omdbRatings as rating (rating.source)}
			<div class="rating-badge" title={`${rating.source}: ${rating.rawValue}`}>
				{#if rating.logoAsset}
					<img src={rating.logoAsset} alt={rating.source} width="16" height="16" />
				{:else}
					<span class="rating-source">{rating.source}</span>
				{/if}
				<span class="rating-score">{rating.normalizedValue}</span>
			</div>
		{/each}
	</div>
{/if}

<style>
	.unreleased {
		color: var(--color-text);
		font-size: var(--text-body-md);
	}

	.rating-grid {
		display: inline-grid;
		grid-template-columns: repeat(2, max-content);
		column-gap: var(--space-lg);
		row-gap: var(--space-md);
		align-items: center;
	}

	.rating-grid.is-single {
		grid-template-columns: max-content;
	}

	.rating-grid:not(.is-single) > .rating-badge:nth-child(even) {
		justify-self: end;
	}

	.rating-badge {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		padding: var(--space-xs) 6px;
		border-radius: var(--radius-sm);
		background-color: var(--color-secondary);
		box-shadow: 0 2px 6px var(--color-overlay);
	}

	.rating-badge img {
		width: 16px;
		height: 16px;
		object-fit: contain;
		flex-shrink: 0;
	}

	.rating-source {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.rating-score {
		font-weight: 700;
		font-size: var(--text-body-md);
		line-height: 1.15;
		color: var(--color-on-secondary);
		font-variant-numeric: tabular-nums;
	}
</style>
