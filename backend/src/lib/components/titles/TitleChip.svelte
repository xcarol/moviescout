<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import type { TitleSummary } from '$lib/types/tmdb';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		item: TitleSummary;
		subtitle?: string;
		priority?: 'high' | 'low' | 'normal';
		lazy?: boolean;
	}

	let { item, subtitle = '', priority = 'normal', lazy = true }: Props = $props();

	const year = $derived(item.releaseDate ? item.releaseDate.slice(0, 4) : '');
	const score = $derived(
		item.voteAverage > 0
			? item.voteAverage === 10
				? '10'
				: item.voteAverage.toFixed(2)
			: null
	);
	const href = $derived(`/${item.mediaType}/${item.id}`);
</script>

<a class="title-chip" {href}>
	<div class="chip-poster">
		<PosterImage
			path={item.posterPath}
			fallbackType={item.mediaType === 'movie' ? 'movie' : 'tvshow'}
			alt={item.title}
			size={TMDB_IMAGE_SIZE.w300}
			aspectRatio="2 / 3"
			radius="0px"
			{priority}
			{lazy}
		/>
	</div>

	<div class="chip-info">
		<p class="chip-title">{item.title}</p>
		{#if subtitle}
			<p class="chip-subtitle">{subtitle}</p>
		{:else if year}
			<p class="chip-subtitle">{year}</p>
		{/if}
		{#if score}
			<div class="chip-rating" aria-label={`TMDB ${score}`}>
				<svg
					viewBox="0 0 24 24"
					width="16"
					height="16"
					fill="currentColor"
					class="star-icon"
					aria-hidden="true"
				>
					<path
						d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
					/>
				</svg>
				<span>{score}</span>
			</div>
		{/if}
	</div>
</a>

<style>
	.title-chip {
		flex: 0 0 148px;
		scroll-snap-align: start;
		display: flex;
		flex-direction: column;
		border-radius: var(--radius-chip);
		overflow: hidden;
		background-color: var(--color-surface-elevated);
		border: 1px solid transparent;
		transition:
			border-color 150ms ease,
			transform 150ms ease;
	}

	.title-chip:hover {
		border-color: var(--color-primary);
		transform: translateY(-2px);
	}

	.chip-poster {
		position: relative;
		width: 100%;
	}

	.chip-info {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
		padding: var(--space-sm);
		flex: 1 1 auto;
	}

	.chip-title {
		font-size: var(--text-body-md);
		font-weight: 700;
		line-height: 1.3;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.chip-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.chip-rating {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xxs);
		color: var(--color-text);
		font-size: var(--text-body-md);
		font-variant-numeric: tabular-nums;
	}

	.star-icon {
		color: var(--color-gold);
		flex-shrink: 0;
	}
</style>
