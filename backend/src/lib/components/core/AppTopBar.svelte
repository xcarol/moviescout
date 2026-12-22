<script lang="ts">
	import { page } from '$app/state';
	import { APP_NAME } from '$lib/constants/app';
	import { LOGO_ICON_ASSET } from '$lib/constants/urls';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { AuthUser, UserProfile } from '$lib/types/user';
	import { onMount } from 'svelte';

	interface Props {
		locale: SupportedLocale;
		user: AuthUser | null;
		profile: UserProfile | null;
		drawerId: string;
		drawerOpen: boolean;
		onOpenDrawer: () => void;
		onOpenUserSearch?: () => void;
	}

	let {
		locale,
		user,
		profile,
		drawerId,
		drawerOpen,
		onOpenDrawer,
		onOpenUserSearch
	}: Props = $props();

	let headerEl: HTMLElement | undefined = $state();

	onMount(() => {
		if (!headerEl) return;
		const syncHeight = () => {
			if (headerEl) {
				const h = headerEl.getBoundingClientRect().height;
				if (h > 0) {
					document.documentElement.style.setProperty('--site-header-height', `${h}px`);
				}
			}
		};
		syncHeight();
		const observer = new ResizeObserver(syncHeight);
		observer.observe(headerEl);
		window.addEventListener('resize', syncHeight, { passive: true });
		return () => {
			observer.disconnect();
			window.removeEventListener('resize', syncHeight);
		};
	});

	const viewTitle = $derived.by(() => {
		const path = page.url.pathname;
		if (path === '/watchlist' || path.startsWith('/watchlist/')) {
			return t(locale, 'watchlistTitle');
		}
		if (path === '/rates' || path.startsWith('/rates/')) {
			return t(locale, 'rateslistTitle');
		}
		if (path === '/discover' || path.startsWith('/discover/')) {
			return t(locale, 'discoverlistTitle');
		}
		if (path === '/following' || path.startsWith('/following/')) {
			return t(locale, 'followingTab');
		}
		if (path.startsWith('/user/')) {
			const data = (page.data ?? {}) as Record<string, unknown>;
			const userDetails = data.userDetails as
				| { profile?: { username?: string } | null }
				| undefined;
			return userDetails?.profile?.username || t(locale, 'user');
		}
		if (path === '/search' || path.startsWith('/search/')) {
			return t(locale, 'searchTitle');
		}
		if (path === '/settings/import/imdb') {
			return t(locale, 'imdbImport');
		}
		if (path === '/settings/import/tmdb') {
			return t(locale, 'tmdbImportScreenTitle');
		}
		if (path === '/settings' || path.startsWith('/settings/')) {
			return t(locale, 'settings');
		}
		if (path === '/login' || path.startsWith('/login/')) {
			return t(locale, 'loginTitle');
		}

		const data = (page.data ?? {}) as Record<string, unknown>;
		const details = data.details as { title?: string } | undefined;
		if (details?.title) return details.title;
		const titleName = data.titleName as string | undefined;
		if (titleName) return titleName;
		const season = data.season as { seriesName?: string } | undefined;
		if (season?.seriesName) return season.seriesName;
		const episode = data.episode as { seriesName?: string } | undefined;
		if (episode?.seriesName) return episode.seriesName;
		const person = data.person as { name?: string } | undefined;
		if (person?.name) return person.name;
		const personName = data.personName as string | undefined;
		if (personName) return personName;
		const collection = data.collection as { name?: string } | undefined;
		if (collection?.name) return collection.name;

		return APP_NAME;
	});

	const showUserSearchBtn = $derived(
		page.url.pathname === '/following' && Boolean(user) && Boolean(profile?.isPublic)
	);
	const brandHref = $derived(user ? '/watchlist' : '/');
</script>

<a class="skip-link" href="#main-content">{tw(locale, 'skipToContent')}</a>

<header class="app-top-bar" bind:this={headerEl}>
	<div class="top-bar-inner">
		<div class="top-bar-start">
			<button
				type="button"
				class="menu-btn"
				aria-label={tw(locale, 'openMenu')}
				aria-expanded={drawerOpen}
				aria-controls={drawerId}
				onclick={onOpenDrawer}
			>
				<svg
					viewBox="0 0 24 24"
					width="24"
					height="24"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					aria-hidden="true"
				>
					<line x1="3" x2="21" y1="6" y2="6" />
					<line x1="3" x2="21" y1="12" y2="12" />
					<line x1="3" x2="21" y1="18" y2="18" />
				</svg>
			</button>

			<span class="top-bar-title">{viewTitle}</span>
		</div>

		<div class="top-bar-end">
			{#if showUserSearchBtn && onOpenUserSearch}
				<button
					type="button"
					class="menu-btn"
					aria-label={t(locale, 'searchUsers')}
					title={t(locale, 'searchUsers')}
					onclick={onOpenUserSearch}
				>
					<svg
						viewBox="0 0 24 24"
						width="22"
						height="22"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
						aria-hidden="true"
					>
						<circle cx="11" cy="11" r="8" />
						<path d="m21 21-4.3-4.3" />
					</svg>
				</button>
			{/if}

			<a class="brand-badge" href={brandHref} aria-label={APP_NAME}>
				<img src={LOGO_ICON_ASSET} alt="" width="24" height="24" class="brand-logo" />
				<span class="brand-text">{APP_NAME}</span>
			</a>
		</div>
	</div>
</header>

<style>
	.app-top-bar {
		position: sticky;
		inset-block-start: 0;
		z-index: 40;
		background-color: var(--color-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.top-bar-inner {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		min-block-size: 56px;
		padding-inline: var(--space-md) var(--space-lg);
	}

	.top-bar-start {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		min-inline-size: 0;
		flex: 1 1 auto;
	}

	.menu-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 40px;
		block-size: 40px;
		padding: 0;
		border-radius: var(--radius-full);
		border: none;
		background: transparent;
		color: var(--color-text);
		cursor: pointer;
		flex-shrink: 0;
		transition: background-color 150ms ease;
	}

	.menu-btn:hover {
		background-color: var(--color-surface);
	}

	.top-bar-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.top-bar-end {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		flex-shrink: 0;
	}

	.brand-badge {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		padding: var(--space-xxs) var(--space-sm);
		border-radius: var(--radius-sm);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		font-weight: 700;
		flex-shrink: 0;
		transition: color 150ms ease, background-color 150ms ease;
	}

	.brand-badge:hover {
		color: var(--color-text);
		background-color: var(--color-surface);
	}

	.brand-logo {
		border-radius: var(--radius-xs);
		flex-shrink: 0;
	}

	@media (max-width: 480px) {
		.top-bar-inner {
			padding-inline: var(--space-sm) var(--space-md);
		}

		.brand-text {
			display: none;
		}
	}
</style>
