<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, type SupportedLocale } from '$lib/i18n';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { TitleLightMeta } from '$lib/types/tmdb';
	import type { UserTitleEntry } from '$lib/types/user';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		entry: UserTitleEntry;
		locale: SupportedLocale;
		light?: TitleLightMeta | null;
	}

	let { entry, locale, light = null }: Props = $props();

	const displayTitle = $derived(light?.title || entry.name);
	const displayPoster = $derived(light?.posterPath ?? entry.posterPath);
	const href = $derived(`/${entry.mediaType}/${entry.tmdbId}`);
</script>

<article class="pinned-chip">
	<div class="pinned-poster">
		<PosterImage
			path={displayPoster}
			fallbackType={entry.mediaType === 'movie' ? 'movie' : 'tvshow'}
			alt={displayTitle}
			size={TMDB_IMAGE_SIZE.w300}
			radius="0px"
			fillHeight={true}
			lazy={true}
		/>

		<div class="pin-badge">
			<button
				type="button"
				class="pin-btn"
				aria-label={t(locale, 'unpin')}
				title={t(locale, 'unpin')}
				onclick={() => userLists.togglePin(entry.mediaType, entry.tmdbId, locale)}
			>
				<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true">
					<path d="M16 9V4h1c.55 0 1-.45 1-1s-.45-1-1-1H7c-.55 0-1 .45-1 1s.45 1 1 1h1v5c0 1.66-1.34 3-3 3v2h5.97v7l1 1 1-1v-7H19v-2c-1.66 0-3-1.34-3-3z" />
				</svg>
			</button>
		</div>
	</div>

	<a class="pinned-link" {href}>
		<span class="pinned-title">{displayTitle}</span>
	</a>
</article>

<style>
	.pinned-chip {
		position: relative;
		flex: 0 0 100px;
		inline-size: 100px;
		block-size: 165px;
		display: flex;
		flex-direction: column;
		border-radius: var(--radius-chip);
		background-color: var(--color-surface-elevated);
		border: 1px solid transparent;
		overflow: clip;
		scroll-snap-align: start;
		transition:
			border-color 150ms ease,
			transform 150ms ease;
	}

	.pinned-chip:hover {
		border-color: var(--color-primary);
		transform: translateY(-1px);
	}

	.pinned-poster {
		position: relative;
		flex: 1 1 auto;
		display: flex;
		min-block-size: 0;
	}

	.pin-badge {
		position: absolute;
		inset-block-start: 0;
		inset-inline-end: 0;
		z-index: 3;
		padding: var(--space-xxs);
		border-end-start-radius: var(--radius-sm);
		background-color: rgba(0, 0, 0, 0.54);
	}

	.pin-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 26px;
		block-size: 26px;
		padding: 0;
		border: none;
		border-radius: var(--radius-xs);
		background: transparent;
		color: var(--color-gold);
		cursor: pointer;
	}

	.pin-btn:hover {
		background-color: rgba(255, 255, 255, 0.12);
	}

	.pinned-link {
		display: block;
		padding: var(--space-xs) var(--space-sm);
	}

	.pinned-link::after {
		content: '';
		position: absolute;
		inset: 0;
		z-index: 1;
	}

	.pinned-title {
		display: block;
		font-size: var(--text-body-sm);
		font-weight: 700;
		line-height: 1.3;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
</style>
