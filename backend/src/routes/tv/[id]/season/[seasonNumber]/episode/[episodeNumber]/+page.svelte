<script lang="ts">
	import AppPromoBanner from '$lib/components/core/AppPromoBanner.svelte';
	import ExpandableText from '$lib/components/core/ExpandableText.svelte';
	import HorizontalRail from '$lib/components/core/HorizontalRail.svelte';
	import MediaCarousel from '$lib/components/core/MediaCarousel.svelte';
	import PersonChip from '$lib/components/people/PersonChip.svelte';
	import RateDialog from '$lib/components/titles/RateDialog.svelte';
	import RatingBadges from '$lib/components/titles/RatingBadges.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TrailerModal from '$lib/components/titles/TrailerModal.svelte';
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, translateJob, tw } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import { formatDate } from '$lib/utils/date';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();
	const ep = $derived(data.episode);
	const episodeContextTitle = $derived(
		`${ep.seriesName} - ${t(data.locale, 'seasonLabel', { count: ep.seasonNumber })}, ${t(data.locale, 'episodeLabel', { count: ep.episodeNumber })}`
	);
	let rateDialog: RateDialog | undefined = $state();

	const userEpEntry = $derived(
		userLists.getEpisodeEntry(ep.id, ep.tvId, ep.seasonNumber, ep.episodeNumber)
	);
	const userEpRating = $derived(userEpEntry?.rating ?? 0);
	const userEpRatingText = $derived(
		userEpRating > 0 ? (userEpRating === 10 ? '10' : userEpRating.toFixed(1)) : '-.-'
	);

	function handleOpenEpisodeRate() {
		if (!userLists.isLoggedIn) {
			showSnackBar(t(data.locale, 'signInToWatchlist'));
			return;
		}
		rateDialog?.open(userEpRating);
	}

	async function handleEpisodeRateSubmit(nextRating: number) {
		await userLists.setEpisodeRating(
			{
				episodeTmdbId: ep.id,
				showTmdbId: ep.tvId,
				seasonNumber: ep.seasonNumber,
				episodeNumber: ep.episodeNumber
			},
			nextRating,
			data.locale
		);
	}

	const episodeStills = $derived.by(() => {
		if (ep.images.length > 0) return ep.images;
		return ep.stillPath ? [ep.stillPath] : [];
	});
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogType="video.episode"
	ogImage={data.seo.ogImage}
	locale={data.locale}
	jsonLd={data.seo.jsonLd}
/>

<article class="episode-page content-container">
	<nav class="breadcrumb" aria-label="Breadcrumb">
		<a class="crumb-link" href={`/tv/${ep.tvId}`}>{ep.seriesName}</a>
		<span aria-hidden="true">/</span>
		<a class="crumb-link" href={`/tv/${ep.tvId}/season/${ep.seasonNumber}`}>
			{ep.seasonName || t(data.locale, 'seasonLabel', { count: ep.seasonNumber })}
		</a>
	</nav>

	<div class="hero-still">
		<MediaCarousel
			images={episodeStills}
			fallbackType="tvshow-backdrop"
			alt={ep.name}
			aspectRatio="16 / 9"
			size={TMDB_IMAGE_SIZE.w780}
			firstPriority="high"
			label={t(data.locale, 'gallery')}
		/>
	</div>

	<header class="episode-header">
		<h1 class="episode-heading">{ep.name}</h1>

		<div class="meta-row">
			{#if ep.airDate}
				<span>{tw(data.locale, 'airDate')}: {formatDate(ep.airDate, data.locale)}</span>
			{/if}
			{#if ep.runtime}
				<span>{ep.runtime} {tw(data.locale, 'minutesShort')}</span>
			{/if}
		</div>

		<div class="actions-row">
			<div class="episode-ratings-left">
				<RatingBadges tmdbVoteAverage={ep.voteAverage} tmdbVoteCount={ep.voteCount} />

				<button
					type="button"
					class="ep-rate-btn"
					class:is-disabled={!userLists.isLoggedIn}
					aria-label={`${t(data.locale, 'your_rate')}: ${userEpRatingText}`}
					onclick={handleOpenEpisodeRate}
				>
					<svg
						viewBox="0 0 24 24"
						width="18"
						height="18"
						fill="currentColor"
						class="ep-rate-star"
						aria-hidden="true"
					>
						<path
							d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
						/>
					</svg>
					<span>{userEpRatingText}</span>
				</button>
			</div>

			<TrailerModal
				videos={ep.videos}
				playLabel={tw(data.locale, 'playTrailer')}
				closeLabel={tw(data.locale, 'close')}
				trailerLabel={t(data.locale, 'trailer')}
			/>
		</div>
	</header>

	{#if ep.overview}
		<section class="section-block">
			<ExpandableText
				text={ep.overview}
				maxLines={6}
				moreLabel={tw(data.locale, 'showMore')}
				lessLabel={tw(data.locale, 'showLess')}
			/>
		</section>
	{/if}

	{#if ep.episodeNumber > 1 || (ep.totalEpisodesInSeason > 0 && ep.episodeNumber < ep.totalEpisodesInSeason)}
		<nav class="episode-pager" aria-label={t(data.locale, 'episodes')}>
			{#if ep.episodeNumber > 1}
				<a
					class="pager-link"
					href={`/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber - 1}`}
				>
					&larr; {tw(data.locale, 'previousEpisode')}
				</a>
			{:else}
				<span></span>
			{/if}
			{#if ep.totalEpisodesInSeason > 0 && ep.episodeNumber < ep.totalEpisodesInSeason}
				<a
					class="pager-link"
					href={`/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber + 1}`}
				>
					{tw(data.locale, 'nextEpisode')} &rarr;
				</a>
			{/if}
		</nav>
	{/if}

	<section class="section-block">
		<AppPromoBanner locale={data.locale} compact={userLists.isLoggedIn} />
	</section>

	{#if ep.cast.length > 0}
		{#snippet seeAllEpisodeCast()}
			<a
				class="see-all-link"
				href={`/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber}/credits?role=cast`}
			>
				{t(data.locale, 'seeThemAll')}<span class="visually-hidden"> — {t(data.locale, 'cast')}</span>
			</a>
		{/snippet}
		<section class="section-block">
			<HorizontalRail title={t(data.locale, 'cast')} action={seeAllEpisodeCast}>
				{#each ep.cast.slice(0, 20) as person (person.id)}
					<PersonChip {person} contextTitle={episodeContextTitle} />
				{/each}
			</HorizontalRail>
		</section>
	{/if}

	{#if ep.crew.length > 0}
		{#snippet seeAllEpisodeCrew()}
			<a
				class="see-all-link"
				href={`/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber}/credits?role=crew`}
			>
				{t(data.locale, 'seeThemAll')}<span class="visually-hidden"> — {t(data.locale, 'crew')}</span>
			</a>
		{/snippet}
		<section class="section-block">
			<HorizontalRail title={t(data.locale, 'crew')} action={seeAllEpisodeCrew}>
				{#each ep.crew.slice(0, 20) as person (person.id)}
					<PersonChip
						{person}
						roleText={translateJob(person.role, data.locale)}
						contextTitle={episodeContextTitle}
						isCrew={true}
					/>
				{/each}
			</HorizontalRail>
		</section>
	{/if}
	{#if userLists.isLoggedIn}
		<RateDialog
			bind:this={rateDialog}
			locale={data.locale}
			titleName={ep.name || t(data.locale, 'episodeLabel', { count: ep.episodeNumber })}
			initialRate={userEpRating}
			initialDate={userEpEntry?.ratedDate ?? ''}
			onSubmit={handleEpisodeRateSubmit}
		/>
	{/if}
</article>

<style>
	.episode-ratings-left {
		display: inline-flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-md);
	}

	.ep-rate-btn {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		min-block-size: 34px;
		padding: 4px 10px;
		border-radius: var(--radius-sm);
		border: 2px solid var(--color-text-muted);
		background-color: transparent;
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
		font-weight: 700;
		font-variant-numeric: tabular-nums;
		cursor: pointer;
		transition:
			border-color 150ms ease,
			background-color 150ms ease;
	}

	.ep-rate-btn:hover:not(.is-disabled) {
		border-color: var(--color-primary);
		background-color: var(--color-surface);
	}

	.ep-rate-btn.is-disabled {
		border-color: var(--color-outline);
		color: var(--color-text-subtle);
		opacity: 0.65;
	}

	.ep-rate-star {
		color: var(--color-primary);
		flex-shrink: 0;
	}

	.ep-rate-btn.is-disabled .ep-rate-star {
		color: var(--color-text-subtle);
	}
	.episode-page {
		display: flex;
		flex-direction: column;
		gap: var(--space-xl);
		padding-block: var(--space-lg);
	}

	.breadcrumb {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-sm);
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.crumb-link {
		color: var(--color-primary);
		font-weight: 600;
	}

	.crumb-link:hover {
		text-decoration: underline;
	}

	.episode-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
	}

	.episode-heading {
		font-size: clamp(1.35rem, 2.5vw, 2rem);
		font-weight: 800;
		line-height: 1.2;
	}

	.meta-row {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-md);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
	}

	.actions-row {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		width: 100%;
		margin-block-start: var(--space-xs);
	}

	.section-block {
		padding-block-start: var(--space-lg);
		border-block-start: 1px solid var(--color-border);
	}

	.episode-pager {
		display: flex;
		justify-content: space-between;
		gap: var(--space-md);
		padding-block-start: var(--space-md);
		border-block-start: 1px solid var(--color-border);
	}

	.pager-link {
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		background-color: var(--color-surface);
		border: 1px solid var(--color-outline);
		font-size: var(--text-body-sm);
		font-weight: 600;
	}

	.pager-link:hover {
		border-color: var(--color-primary);
	}

	.see-all-link {
		font-size: var(--text-body-sm);
		font-weight: 600;
		color: var(--color-primary);
		white-space: nowrap;
	}

	.see-all-link:hover {
		text-decoration: underline;
	}
</style>
