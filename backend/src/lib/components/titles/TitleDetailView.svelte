<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import {
		t,
		translateCountry,
		translateGenre,
		translateJob,
		translateLanguage,
		translateStatus,
		tw,
		type SupportedLocale
	} from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { TitleDetails } from '$lib/types/tmdb';
	import type { TitleComment } from '$lib/types/user';
	import { getPrimaryHeaderCredit } from '$lib/utils/credits';
	import { untrack } from 'svelte';
	import AppPromoBanner from '../core/AppPromoBanner.svelte';
	import ClickableNames from '../core/ClickableNames.svelte';
	import CreditsInfo from '../core/CreditsInfo.svelte';
	import ExpandableText from '../core/ExpandableText.svelte';
	import ExternalLinks from '../core/ExternalLinks.svelte';
	import HorizontalRail from '../core/HorizontalRail.svelte';
	import ImageLightboxModal from '../core/ImageLightboxModal.svelte';
	import MediaCarousel from '../core/MediaCarousel.svelte';
	import PosterImage from '../core/PosterImage.svelte';
	import PersonChip from '../people/PersonChip.svelte';
	import CommentDialog from './CommentDialog.svelte';
	import RatingBadges from './RatingBadges.svelte';
	import TitleActionButtons from './TitleActionButtons.svelte';
	import TitleChip from './TitleChip.svelte';
	import TitleCommentsSection from './TitleCommentsSection.svelte';
	import TrailerModal from './TrailerModal.svelte';
	import UserRateControls from './UserRateControls.svelte';
	import WatchProviders from './WatchProviders.svelte';

	interface Props {
		details: TitleDetails;
		locale: SupportedLocale;
		comments?: TitleComment[];
	}

	let { details, locale, comments: initialComments = [] }: Props = $props();

	let posterLightbox: ImageLightboxModal | undefined = $state();
	let commentDialog: CommentDialog | undefined = $state();
	let comments = $state<TitleComment[]>(untrack(() => [...initialComments]));

	$effect(() => {
		comments = [...initialComments];
	});

	const currentUserId = $derived(userLists.user?.id ?? null);
	const userComment = $derived(
		currentUserId ? (comments.find((c) => c.userId === currentUserId) ?? null) : null
	);

	async function handleSaveComment(text: string, isPublic: boolean): Promise<boolean> {
		try {
			const response = await fetch('/api/user/comments', {
				method: 'PUT',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					mediaType: details.mediaType,
					tmdbId: details.id,
					comment: text,
					isPublic
				})
			});
			if (!response.ok) throw new Error('Save failed');
			const data = (await response.json()) as { comment?: TitleComment };
			if (!data.comment) throw new Error('Missing comment');
			const saved = data.comment;
			const others = comments.filter((c) => c.userId !== saved.userId);
			comments = [saved, ...others];
			return true;
		} catch {
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	async function handleToggleCommentVisibility(comment: TitleComment): Promise<void> {
		await handleSaveComment(comment.comment, !comment.isPublic);
	}

	async function handleDeleteComment(): Promise<boolean> {
		try {
			const response = await fetch('/api/user/comments', {
				method: 'DELETE',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					mediaType: details.mediaType,
					tmdbId: details.id
				})
			});
			if (!response.ok) throw new Error('Delete failed');
			if (currentUserId) {
				comments = comments.filter((c) => c.userId !== currentUserId);
			}
			return true;
		} catch {
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	const hasProviders = $derived(
		details.providers.free.length > 0 ||
			details.providers.ads.length > 0 ||
			details.providers.flatrate.length > 0 ||
			details.providers.rent.length > 0 ||
			details.providers.buy.length > 0
	);

	const isMovie = $derived(details.mediaType === 'movie');
	const heroImages = $derived.by(() => {
		if (details.images.length > 0) return details.images;
		return details.backdropPath ? [details.backdropPath] : [];
	});

	const releaseYear = $derived(details.releaseDate ? details.releaseDate.slice(0, 4) : '');

	const releaseDatesText = $derived.by(() => {
		if (isMovie || !releaseYear) return releaseYear;
		const isOnAir =
			details.status === 'Returning Series' ||
			details.status === 'In Production' ||
			details.status === 'Planned';
		if (isOnAir) return `${releaseYear} - ...`;
		if (details.lastAirDate) {
			return `${releaseYear} - ${details.lastAirDate.slice(0, 4)}`;
		}
		return releaseYear;
	});

	const isUnreleased = $derived.by(() => {
		if (!details.releaseDate) return false;
		const ts = Date.parse(details.releaseDate);
		return !Number.isNaN(ts) && ts > Date.now();
	});

	const formattedRuntime = $derived.by(() => {
		if (isMovie && details.runtime) {
			const hours = Math.floor(details.runtime / 60);
			const minutes = details.runtime % 60;
			return hours > 0 ? `${hours}h ${minutes}m` : `${minutes}m`;
		}
		if (!isMovie && details.episodeRunTime.length > 0) {
			return `${details.episodeRunTime[0]} ${tw(locale, 'minutesShort')}`;
		}
		return '';
	});

	const dateAndDurationText = $derived.by(() => {
		const durationPart = formattedRuntime || t(locale, 'unknownDuration');
		const seasonsPart =
			!isMovie && details.numberOfSeasons && details.numberOfSeasons > 0
				? ` - ${t(locale, 'seasonsCount', { count: details.numberOfSeasons })}`
				: '';
		const fullDuration = `${durationPart}${seasonsPart}`;
		return releaseDatesText ? `${releaseDatesText} - ${fullDuration}` : fullDuration;
	});

	const genresText = $derived(
		details.genres.map((genre) => translateGenre(genre.id, locale) ?? genre.name).join(', ')
	);

	const headerCredit = $derived(getPrimaryHeaderCredit(details.crew));
	const hasMetaInfo = $derived(
		Boolean(
			details.originalTitle ||
				details.originalLanguage ||
				details.originCountry.length > 0 ||
				details.status
		)
	);

	const visibleSeasons = $derived(
		[...details.seasons].sort((a, b) => {
			if (a.seasonNumber === 0) return 1;
			if (b.seasonNumber === 0) return -1;
			return a.seasonNumber - b.seasonNumber;
		})
	);

	const actionTarget = $derived({
		id: details.id,
		mediaType: details.mediaType,
		title: details.title,
		posterPath: details.posterPath,
		voteAverage: details.voteAverage
	});
</script>

<article class="detail-page content-container">
	<div class="hero-header">
		<div class="hero-backdrop">
			<MediaCarousel
				images={heroImages}
				fallbackType={isMovie ? 'movie-backdrop' : 'tvshow-backdrop'}
				alt={details.title}
				aspectRatio="16 / 9"
				size={TMDB_IMAGE_SIZE.w780}
				firstPriority="high"
				label={t(locale, 'gallery')}
			/>
		</div>

		<header class="title-header">
			<div class="header-main">
				<div class="poster-col">
					{#if details.posterPath}
						<button
							type="button"
							class="poster-trigger"
							aria-label={details.title}
							onclick={() => posterLightbox?.openAt(0)}
						>
							<PosterImage
								path={details.posterPath}
								fallbackType={isMovie ? 'movie' : 'tvshow'}
								alt={details.title}
								size={TMDB_IMAGE_SIZE.w500}
								aspectRatio="2 / 3"
								radius="var(--radius-card)"
								priority={heroImages.length === 0 ? 'high' : 'normal'}
							/>
						</button>
					{:else}
						<PosterImage
							path={null}
							fallbackType={isMovie ? 'movie' : 'tvshow'}
							alt={details.title}
							size={TMDB_IMAGE_SIZE.w500}
							aspectRatio="2 / 3"
							radius="var(--radius-card)"
							priority={heroImages.length === 0 ? 'high' : 'normal'}
						/>
					{/if}
				</div>

				<div class="summary-col">
					<div class="summary-top">
						<h1 class="title-heading">{details.title}</h1>

						<div class="meta-line">
							<span class="date-duration">{dateAndDurationText}</span>
							{#if details.certification}
								<span class="cert-badge">{details.certification}</span>
							{/if}
						</div>

						{#if headerCredit}
							<div class="header-credit">
								<span class="header-credit-label">{t(locale, headerCredit.labelKey)}</span>
								<ClickableNames
									people={headerCredit.people}
									{locale}
									useEllipsis={true}
									contextTitle={details.title}
								/>
							</div>
						{/if}
					</div>

					{#if genresText}
						<p class="genres-text">{genresText}</p>
					{/if}
				</div>
			</div>

			{#if details.tagline}
				<p class="tagline">{details.tagline}</p>
			{/if}

			<div class="header-actions-bar">
				<TitleActionButtons
					target={actionTarget}
					{locale}
					status={details.status}
					order="detail"
					hasComment={userComment !== null}
					onCommentClick={() => commentDialog?.open(userComment)}
				/>
				<TrailerModal
					videos={details.videos}
					playLabel={tw(locale, 'playTrailer')}
					closeLabel={tw(locale, 'close')}
					trailerLabel={t(locale, 'trailer')}
				/>
			</div>

			<div class="actions-row">
				<RatingBadges
					tmdbVoteAverage={details.voteAverage}
					tmdbVoteCount={details.voteCount}
					omdbRatings={details.omdbRatings}
					{isUnreleased}
					notReleasedText={t(locale, 'notReleasedYet')}
				/>
				{#if !isUnreleased}
					<UserRateControls target={actionTarget} {locale} status={details.status} />
				{/if}
			</div>
		</header>
	</div>

	{#if details.overview}
		<section class="section-block">
			<ExpandableText
				text={details.overview}
				maxLines={4}
				moreLabel={tw(locale, 'showMore')}
				lessLabel={tw(locale, 'showLess')}
			/>
		</section>
	{/if}

	{#if hasMetaInfo || details.crew.length > 0}
		<section class="section-block metadata-section">
			{#if hasMetaInfo}
				<div class="meta-grid">
					{#if details.originalTitle}
						<div class="meta-field">
							<span class="field-label">{t(locale, 'originaTitle')}</span>
							<span class="field-value">{details.originalTitle}</span>
						</div>
					{/if}
					{#if details.originalLanguage}
						<div class="meta-field">
							<span class="field-label">{t(locale, 'originalLanguage')}</span>
							<span class="field-value">
								{translateLanguage(details.originalLanguage, locale)}
							</span>
						</div>
					{/if}
					{#if details.originCountry.length > 0}
						<div class="meta-field">
							<span class="field-label">{t(locale, 'originCountry')}</span>
							<span class="field-value">
								{details.originCountry.map((c) => translateCountry(c, locale)).join(', ')}
							</span>
						</div>
					{/if}
					{#if details.status}
						<div class="meta-field">
							<span class="field-label">{tw(locale, 'status')}</span>
							<span class="field-value">{translateStatus(details.status, locale)}</span>
						</div>
					{/if}
				</div>
			{/if}

			<CreditsInfo
				crew={details.crew}
				mediaType={details.mediaType}
				{locale}
				contextTitle={details.title}
			/>
		</section>
	{/if}

	{#if details.belongsToCollection}
		<section class="section-block">
			<a class="collection-card" href={`/collection/${details.belongsToCollection.id}`}>
				<div class="collection-thumb">
					<PosterImage
						path={details.belongsToCollection.posterPath}
						fallbackType="movie"
						alt={details.belongsToCollection.name}
						size={TMDB_IMAGE_SIZE.w185}
						aspectRatio="2 / 3"
						radius="var(--radius-card)"
						lazy={true}
					/>
				</div>
				<div class="collection-info">
					<span class="collection-kicker">{t(locale, 'seeCollection')}</span>
					<span class="collection-name">{details.belongsToCollection.name}</span>
				</div>
			</a>
		</section>
	{/if}

	<section class="section-block">
		<ExternalLinks
			mediaType={details.mediaType}
			id={details.id}
			links={details.externalLinks}
			heading={t(locale, 'watchOn')}
		/>
	</section>

	{#if hasProviders}
		<section class="section-block">
			<WatchProviders providers={details.providers} {locale} />
		</section>
	{/if}

	<section class="section-block">
		<AppPromoBanner {locale} compact={userLists.isLoggedIn} />
	</section>

	{#if !isMovie && visibleSeasons.length > 0}
		<section class="section-block">
			<HorizontalRail title={t(locale, 'selectSeason')}>
				{#each visibleSeasons as season (season.id || season.seasonNumber)}
					<a
						class="season-chip"
						href={`/tv/${details.id}/season/${season.seasonNumber}`}
					>
						<PosterImage
							path={season.posterPath}
							fallbackType="tvshow"
							alt={season.name}
							size={TMDB_IMAGE_SIZE.w300}
							aspectRatio="2 / 3"
							radius="0px"
							lazy={true}
						/>
						<div class="season-info">
							<p class="season-title">
								{season.name || t(locale, 'seasonLabel', { count: season.seasonNumber })}
							</p>
							<p class="season-meta">
								{tw(locale, 'episodesCount', { count: season.episodeCount })}
								{#if season.airDate}
									· {season.airDate.slice(0, 4)}
								{/if}
							</p>
						</div>
					</a>
				{/each}
			</HorizontalRail>
		</section>
	{/if}

	{#if details.cast.length > 0}
		{#snippet seeAllCast()}
			<a class="see-all-link" href={`/${details.mediaType}/${details.id}/credits?role=cast`}>
				{t(locale, 'seeThemAll')}<span class="visually-hidden"> — {t(locale, 'cast')}</span>
			</a>
		{/snippet}
		<section class="section-block">
			<HorizontalRail title={t(locale, 'cast')} action={seeAllCast}>
				{#each details.cast.slice(0, 20) as person (person.id)}
					<PersonChip {person} contextTitle={details.title} />
				{/each}
			</HorizontalRail>
		</section>
	{/if}

	{#if details.recommendations.length > 0}
		<section class="section-block">
			<HorizontalRail title={t(locale, 'recommended')}>
				{#each details.recommendations.slice(0, 20) as rec (`${rec.mediaType}-${rec.id}`)}
					<TitleChip item={rec} />
				{/each}
			</HorizontalRail>
		</section>
	{/if}

	{#if details.crew.length > 0}
		{#snippet seeAllCrew()}
			<a class="see-all-link" href={`/${details.mediaType}/${details.id}/credits?role=crew`}>
				{t(locale, 'seeThemAll')}<span class="visually-hidden"> — {t(locale, 'crew')}</span>
			</a>
		{/snippet}
		<section class="section-block">
			<HorizontalRail title={t(locale, 'crew')} action={seeAllCrew}>
				{#each details.crew.slice(0, 20) as person (person.id)}
					<PersonChip
						{person}
						roleText={translateJob(person.role, locale)}
						contextTitle={details.title}
						isCrew={true}
					/>
				{/each}
			</HorizontalRail>
		</section>
	{/if}

	<section class="section-block">
		<TitleCommentsSection
			{comments}
			{currentUserId}
			{locale}
			onAdd={() => commentDialog?.open(null)}
			onEdit={(c) => commentDialog?.open(c)}
			onToggleVisibility={handleToggleCommentVisibility}
			onDelete={() => handleDeleteComment()}
		/>
	</section>

</article>

{#if details.posterPath}
	<ImageLightboxModal
		bind:this={posterLightbox}
		images={[details.posterPath]}
		alt={details.title}
	/>
{/if}

<CommentDialog
	bind:this={commentDialog}
	{locale}
	titleName={details.title}
	onSave={handleSaveComment}
	onDelete={userComment ? handleDeleteComment : undefined}
/>

<style>
	.detail-page {
		display: flex;
		flex-direction: column;
		gap: var(--space-xl);
		padding-block: var(--space-lg);
	}

	.hero-header {
		display: flex;
		flex-direction: column;
	}

	.title-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
	}

	.header-main {
		display: grid;
		grid-template-columns: 148px minmax(0, 1fr);
		gap: var(--space-lg);
		padding-inline-start: var(--space-sm);
		align-items: stretch;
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
		align-self: start;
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
		justify-content: space-between;
		gap: var(--space-sm);
		padding-block: var(--space-sm);
		min-width: 0;
	}

	.summary-top {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		min-width: 0;
	}

	.title-heading {
		font-size: var(--text-title-lg);
		font-weight: 700;
		line-height: 1.25;
		color: var(--color-text);
	}

	.tagline {
		color: var(--color-text-muted);
		font-style: italic;
		font-size: var(--text-body-sm);
		text-align: center;
		padding-block-start: var(--space-xs);
	}

	.meta-line {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-sm);
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
	}

	.cert-badge {
		padding: 2px 6px;
		border-radius: var(--radius-xs);
		border: 1px solid color-mix(in srgb, var(--color-text-muted) 50%, transparent);
		color: var(--color-text-muted);
		font-size: 0.6875rem;
		line-height: 1.2;
	}

	.header-credit {
		display: flex;
		flex-direction: column;
		padding-block-start: var(--space-xs);
		min-width: 0;
	}

	.header-credit-label {
		font-size: var(--text-body-sm);
		font-style: italic;
		color: var(--color-text);
	}

	.genres-text {
		color: var(--color-text-muted);
		font-style: italic;
		font-size: var(--text-body-md);
	}

	.header-actions-bar {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		width: 100%;
		box-sizing: border-box;
		padding-inline-start: var(--space-sm);
		margin-block-start: var(--space-xxs);
	}

	.actions-row {
		display: flex;
		flex-wrap: wrap;
		align-items: flex-end;
		justify-content: space-between;
		gap: var(--space-md);
		width: 100%;
		box-sizing: border-box;
		padding-inline-start: var(--space-md);
		margin-block-start: var(--space-xs);
	}

	.section-block {
		padding-block-start: var(--space-lg);
		border-block-start: 1px solid var(--color-border);
	}

	.metadata-section {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
	}

	.meta-grid {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-md) var(--space-xl);
	}

	.meta-field {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
	}

	.field-label {
		font-size: var(--text-body-sm);
		font-style: italic;
		color: var(--color-text);
	}

	.field-value {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		font-weight: 400;
	}

	.collection-card {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		padding: var(--space-md);
		border-radius: var(--radius-chip);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
	}

	.collection-card:hover {
		border-color: var(--color-primary);
	}

	.collection-thumb {
		width: 56px;
		flex-shrink: 0;
	}

	.collection-info {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
	}

	.collection-kicker {
		font-size: var(--text-body-sm);
		color: var(--color-primary);
		font-weight: 700;
	}

	.collection-name {
		font-size: var(--text-title-md);
		font-weight: 700;
	}

	.season-chip {
		flex: 0 0 148px;
		scroll-snap-align: start;
		display: flex;
		flex-direction: column;
		border-radius: var(--radius-chip);
		overflow: hidden;
		background-color: var(--color-surface-elevated);
		border: 1px solid var(--color-outline-subtle);
	}

	.season-chip:hover {
		border-color: var(--color-primary);
	}

	.season-info {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		padding: var(--space-sm);
	}

	.season-title {
		font-size: var(--text-title-sm);
		font-weight: 600;
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: hidden;
	}

	.season-meta {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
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
