<script lang="ts">
	import { page } from '$app/state';
	import { SEEN_RATING } from '$lib/constants/app';
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { DEFAULT_LOCALE, type SupportedLocale } from '$lib/i18n';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { TitleSummary } from '$lib/types/tmdb';
	import PosterImage from '../core/PosterImage.svelte';
	import TitleActionButtons from './TitleActionButtons.svelte';

	interface Props {
		item: TitleSummary;
		subtitle?: string;
		priority?: 'high' | 'low' | 'normal';
		lazy?: boolean;
		isDimmed?: boolean;
		locale?: SupportedLocale;
		friendRating?: number;
		showOwnRating?: boolean;
	}

	let {
		item,
		subtitle = '',
		priority = 'normal',
		lazy = true,
		isDimmed = false,
		locale,
		friendRating,
		showOwnRating = true
	}: Props = $props();

	const resolvedLocale = $derived<SupportedLocale>(
		locale ?? (page.data?.locale as SupportedLocale | undefined) ?? DEFAULT_LOCALE
	);

	const rateEntry = $derived(userLists.getRateEntry(item.mediaType, item.id));
	const userRating = $derived(rateEntry?.rating ?? 0);
	const shouldDim = $derived(isDimmed || userRating > 0);

	const year = $derived(item.releaseDate ? item.releaseDate.slice(0, 4) : '');
	const score = $derived(
		item.voteAverage > 0
			? item.voteAverage === 10
				? '10'
				: item.voteAverage.toFixed(2)
			: null
	);
	const userScore = $derived(
		userRating > SEEN_RATING ? (userRating === 10 ? '10' : userRating.toFixed(1)) : null
	);
	const effectiveFriendRating = $derived(
		friendRating !== undefined && friendRating > 0 ? friendRating : 0
	);
	const friendScore = $derived(
		effectiveFriendRating > SEEN_RATING
			? effectiveFriendRating === 10
				? '10'
				: effectiveFriendRating.toFixed(1)
			: null
	);
	const showFriendBadge = $derived(effectiveFriendRating > 0);
	const showOwnBadge = $derived(showOwnRating && userRating > 0);
	const href = $derived(`/${item.mediaType}/${item.id}`);

	const actionTarget = $derived({
		id: item.id,
		mediaType: item.mediaType,
		title: item.title,
		posterPath: item.posterPath,
		voteAverage: item.voteAverage
	});
</script>

<article class="title-chip">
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

		{#if shouldDim}
			<div class="watched-overlay" aria-hidden="true"></div>
		{/if}

		<div class="chip-watchlist-badge">
			<TitleActionButtons target={actionTarget} locale={resolvedLocale} watchlistOnly={true} />
		</div>
	</div>

	<div class="chip-info">
		<p class="chip-title">
			<a class="chip-main-link" {href}>{item.title}</a>
		</p>
		{#if subtitle}
			<p class="chip-subtitle">{subtitle}</p>
		{:else if year}
			<p class="chip-subtitle">{year}</p>
		{/if}

		{#if score || showOwnBadge}
			<div class="chip-ratings-row">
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

				{#if showOwnBadge}
					{#if userRating === SEEN_RATING}
						<div class="chip-rating">
							<svg
								viewBox="0 0 24 24"
								width="16"
								height="16"
								fill="currentColor"
								class="user-icon"
								aria-hidden="true"
							>
								<path d="M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z" />
							</svg>
						</div>
					{:else if userScore}
						<div class="chip-rating">
							<svg
								viewBox="0 0 24 24"
								width="16"
								height="16"
								fill="currentColor"
								class="user-icon"
								aria-hidden="true"
							>
								<path
									d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
								/>
							</svg>
							<span>{userScore}</span>
						</div>
					{/if}
				{/if}
			</div>
		{/if}

		{#if showFriendBadge}
			<div class="chip-friend-rating-row">
				{#if effectiveFriendRating === SEEN_RATING}
					<div class="chip-rating">
						<svg
							viewBox="0 0 24 24"
							width="16"
							height="16"
							fill="currentColor"
							class="friend-icon"
							aria-hidden="true"
						>
							<path d="M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z" />
						</svg>
					</div>
				{:else if friendScore}
					<div class="chip-rating">
						<svg
							viewBox="0 0 24 24"
							width="16"
							height="16"
							fill="currentColor"
							class="friend-icon"
							aria-hidden="true"
						>
							<path
								d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
							/>
						</svg>
						<span>{friendScore}</span>
					</div>
				{/if}
			</div>
		{/if}
	</div>
</article>

<style>
	.title-chip {
		position: relative;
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

	.watched-overlay {
		position: absolute;
		inset: 0;
		background-color: var(--color-overlay);
		pointer-events: none;
	}

	.chip-watchlist-badge {
		position: absolute;
		inset-block-start: 0;
		inset-inline-end: 0;
		z-index: 2;
		padding: 1px;
		border-end-start-radius: var(--radius-sm);
		background-color: rgba(0, 0, 0, 0.52);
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

	.chip-main-link::after {
		content: '';
		position: absolute;
		inset: 0;
		z-index: 1;
	}

	.chip-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.chip-ratings-row {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		overflow-x: auto;
		scrollbar-width: none;
	}

	.chip-friend-rating-row {
		display: flex;
		align-items: center;
		min-block-size: 30px;
		overflow-x: auto;
		scrollbar-width: none;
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

	.user-icon {
		color: var(--color-primary);
		flex-shrink: 0;
	}

	.friend-icon {
		color: var(--color-teal);
		flex-shrink: 0;
	}
</style>
