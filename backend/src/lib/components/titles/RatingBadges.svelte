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

	interface BadgeItem {
		title: string;
		logoAsset: string | null;
		alt: string;
		sourceText?: string;
		score: string;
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

	const badges = $derived.by((): BadgeItem[] => {
		const list: BadgeItem[] = [];
		if (formattedTmdb) {
			list.push({
				title: tmdbVoteCount > 0 ? `TMDB (${tmdbVoteCount})` : 'The Movie Database',
				logoAsset: TMDB_LOGO_ASSET,
				alt: 'TMDB',
				score: formattedTmdb
			});
		}
		for (const rating of omdbRatings) {
			list.push({
				title: `${rating.source}: ${rating.rawValue}`,
				logoAsset: rating.logoAsset,
				alt: rating.source,
				sourceText: rating.source,
				score: rating.normalizedValue
			});
		}
		return list;
	});

	const slotCount = $derived(Math.max(4, badges.length));
</script>

{#if isUnreleased && notReleasedText}
	<p class="unreleased">{notReleasedText}</p>
{:else}
	<div class="rating-grid">
		{#each Array.from({ length: slotCount }, (_, i) => i) as idx (idx)}
			{@const badge = badges[idx]}
			{#if badge}
				<div class="rating-badge" title={badge.title}>
					{#if badge.logoAsset}
						<img src={badge.logoAsset} alt={badge.alt} width="16" height="16" />
					{:else if badge.sourceText}
						<span class="rating-source">{badge.sourceText}</span>
					{/if}
					<span class="rating-score">{badge.score}</span>
				</div>
			{:else}
				<div class="rating-placeholder" aria-hidden="true"></div>
			{/if}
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

	.rating-grid > :nth-child(even) {
		justify-self: end;
	}

	.rating-placeholder {
		height: 24px;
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
