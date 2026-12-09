<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, type SupportedLocale } from '$lib/i18n';
	import type { TitleCardItem, TitleLightMeta } from '$lib/types/tmdb';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		item: TitleCardItem;
		locale: SupportedLocale;
		light?: TitleLightMeta | null;
		roleText?: string;
		lazy?: boolean;
	}

	let { item, locale, light = null, roleText = '', lazy = true }: Props = $props();

	const isMovie = $derived(item.mediaType === 'movie');
	const href = $derived(`/${item.mediaType}/${item.id}`);

	const dateLabel = $derived.by(() => {
		const startYear = item.releaseDate ? item.releaseDate.slice(0, 4) : '';
		if (isMovie || !startYear) return startYear;
		if (!light) return startYear;

		const isOnAir =
			light.status === 'Returning Series' ||
			light.status === 'In Production' ||
			light.status === 'Planned';
		const isMiniseries = light.type === 'Miniseries';

		if (!isMiniseries) {
			if (isOnAir) return `${startYear} - ...`;
			if (light.lastAirDate) return `${startYear} - ${light.lastAirDate.slice(0, 4)}`;
		} else if (isOnAir) {
			return `${startYear} - ...`;
		}
		return startYear;
	});

	const typeOrDuration = $derived.by(() => {
		if (isMovie && light?.runtime && light.runtime > 0) {
			const hours = Math.floor(light.runtime / 60);
			const minutes = light.runtime % 60;
			return hours > 0 ? `${hours}h ${minutes}m` : `${minutes}m`;
		}
		if (!isMovie && light?.numberOfSeasons && light.numberOfSeasons > 0) {
			return t(locale, 'seasonsCount', { count: light.numberOfSeasons });
		}
		return isMovie ? t(locale, 'movie') : t(locale, 'tvShow');
	});

	const subtitle = $derived(
		dateLabel && typeOrDuration
			? `${dateLabel} - ${typeOrDuration}`
			: dateLabel || typeOrDuration
	);

	const ratingText = $derived(
		item.voteAverage > 0
			? item.voteAverage === 10
				? '10'
				: item.voteAverage.toFixed(2)
			: ''
	);

	const streamableProviders = $derived(light?.providers ?? []);
</script>

<a class="title-card-link" {href}>
	<article class="title-card">
		<div class="card-poster">
			<PosterImage
				path={item.posterPath}
				fallbackType={isMovie ? 'movie' : 'tvshow'}
				alt={item.title}
				size={TMDB_IMAGE_SIZE.w300}
				radius="var(--radius-card)"
				fillHeight={true}
				{lazy}
			/>
		</div>

		<div class="card-body">
			<h3 class="card-title">{item.title}</h3>

			{#if subtitle}
				<p class="card-subtitle">{subtitle}</p>
			{/if}

			{#if roleText}
				<p class="card-role">{roleText}</p>
			{/if}

			{#if ratingText}
				<div class="card-rating">
					<svg
						viewBox="0 0 24 24"
						width="18"
						height="18"
						fill="currentColor"
						class="star-icon"
						aria-hidden="true"
					>
						<path
							d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
						/>
					</svg>
					<span>{ratingText}</span>
				</div>
			{/if}

			{#if streamableProviders.length > 0}
				<div class="card-providers">
					{#each streamableProviders.slice(0, 6) as provider (provider.providerId)}
						<div class="provider-chip">
							<PosterImage
								path={provider.logoPath}
								fallbackType="provider"
								alt={provider.providerName}
								size={TMDB_IMAGE_SIZE.w45}
								aspectRatio="1 / 1"
								radius="var(--radius-sm)"
								width={30}
								height={30}
								lazy={true}
							/>
						</div>
					{/each}
				</div>
			{/if}
		</div>
	</article>
</a>

<style>
	.title-card-link {
		display: block;
		min-inline-size: 0;
	}

	.title-card {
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

	.title-card-link:hover .title-card {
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
		gap: var(--space-xs);
		padding: var(--space-sm) var(--space-md);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.card-title {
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

	.card-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.card-role {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: clip;
	}

	.card-rating {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		font-size: var(--text-body-md);
		font-weight: 600;
		font-variant-numeric: tabular-nums;
		color: var(--color-text);
	}

	.star-icon {
		color: var(--color-gold);
		flex-shrink: 0;
	}

	.card-providers {
		margin-block-start: auto;
		padding-block-start: var(--space-xs);
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		overflow: clip;
	}

	.provider-chip {
		width: 30px;
		height: 30px;
		flex-shrink: 0;
	}

	@media (max-width: 600px) {
		.title-card {
			border: none;
		}
	}
</style>
