<script lang="ts">
	import { page } from '$app/state';
	import { t, type SupportedLocale } from '$lib/i18n';
	import { searchState } from '$lib/stores/search-state.svelte';

	interface Props {
		locale: SupportedLocale;
		showCommunityTab?: boolean;
	}

	let { locale, showCommunityTab = true }: Props = $props();

	const pathname = $derived(page.url.pathname);
	const isWatchlist = $derived(pathname === '/watchlist' || pathname.startsWith('/watchlist/'));
	const isRates = $derived(pathname === '/rates' || pathname.startsWith('/rates/'));
	const isDiscover = $derived(pathname === '/discover' || pathname.startsWith('/discover/'));
	const isFollowing = $derived(pathname === '/following' || pathname.startsWith('/following/'));
	const isSearch = $derived(pathname === '/search' || pathname.startsWith('/search/'));
</script>

<nav class="nav-rail" aria-label="Primary">
	<ul class="rail-list">
		<li>
			<a
				href="/watchlist"
				class="rail-item"
				aria-current={isWatchlist ? 'page' : undefined}
			>
				<span class="rail-indicator">
					<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">
						<path
							d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"
						/>
					</svg>
				</span>
				<span class="rail-label">{t(locale, 'watchlistTitle')}</span>
			</a>
		</li>

		<li>
			<a href="/rates" class="rail-item" aria-current={isRates ? 'page' : undefined}>
				<span class="rail-indicator">
					<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">
						<path
							d="M20 2H4c-1.1 0-1.99.9-1.99 2L2 22l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zM6 14v-2.47l6.88-6.88c.2-.2.51-.2.71 0l1.77 1.77c.2.2.2.51 0 .71L8.47 14H6zm12 0h-7.5l2-2H18v2z"
						/>
					</svg>
				</span>
				<span class="rail-label">{t(locale, 'rateslistTitle')}</span>
			</a>
		</li>

		<li>
			<a href="/discover" class="rail-item" aria-current={isDiscover ? 'page' : undefined}>
				<span class="rail-indicator">
					<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">
						<path
							d="m19 9 1.25-2.75L23 5l-2.75-1.25L19 1l-1.25 2.75L15 5l2.75 1.25L19 9zm-7.5.5L9 4 6.5 9.5 1 12l5.5 2.5L9 20l2.5-5.5L17 12l-5.5-2.5zM19 15l-1.25 2.75L15 19l2.75 1.25L19 23l1.25-2.75L23 19l-2.75-1.25L19 15z"
						/>
					</svg>
				</span>
				<span class="rail-label">{t(locale, 'discoverlistTitle')}</span>
			</a>
		</li>

		{#if showCommunityTab}
			<li>
				<a
					href="/following"
					class="rail-item"
					aria-current={isFollowing ? 'page' : undefined}
				>
					<span class="rail-indicator">
						<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">
							<path
								d="M16 11c1.66 0 2.99-1.34 2.99-3S17.66 5 16 5c-1.66 0-3 1.34-3 3s1.34 3 3 3zm-8 0c1.66 0 2.99-1.34 2.99-3S9.66 5 8 5C6.34 5 5 6.34 5 8s1.34 3 3 3zm0 2c-2.33 0-7 1.17-7 3.5V19h14v-2.5c0-2.33-4.67-3.5-7-3.5zm8 0c-.29 0-.62.02-.97.05 1.16.84 1.97 1.97 1.97 3.45V19h6v-2.5c0-2.33-4.67-3.5-7-3.5z"
							/>
						</svg>
					</span>
					<span class="rail-label">{t(locale, 'followingTab')}</span>
				</a>
			</li>
		{/if}

		<li>
			<a href={searchState.href} class="rail-item" aria-current={isSearch ? 'page' : undefined}>
				<span class="rail-indicator">
					<svg viewBox="0 0 24 24" width="22" height="22" fill="currentColor" aria-hidden="true">
						<path
							d="M15.5 14h-.79l-.28-.27A6.471 6.471 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z"
						/>
					</svg>
				</span>
				<span class="rail-label">{t(locale, 'searchTitle')}</span>
			</a>
		</li>
	</ul>
</nav>

<style>
	.nav-rail {
		position: sticky;
		inset-block-start: var(--site-header-height);
		block-size: calc(100dvh - var(--site-header-height));
		inline-size: 88px;
		flex-shrink: 0;
		background-color: var(--color-secondary);
		border-inline-end: 1px solid var(--color-border);
		overflow-y: auto;
		scrollbar-width: none;
	}

	.nav-rail::-webkit-scrollbar {
		display: none;
	}

	.rail-list {
		display: flex;
		flex-direction: column;
		align-items: stretch;
		gap: var(--space-sm);
		list-style: none;
		padding: var(--space-md) var(--space-xs);
		margin: 0;
	}

	.rail-item {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-xs);
		padding-block: var(--space-xs);
		border-radius: var(--radius-sm);
		color: var(--color-text-subtle);
		text-align: center;
		transition: color 150ms ease;
	}

	.rail-indicator {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 56px;
		block-size: 32px;
		border-radius: var(--radius-full);
		transition: background-color 150ms ease;
	}

	.rail-item:hover {
		color: var(--color-text);
	}

	.rail-item:hover .rail-indicator {
		background-color: color-mix(in srgb, var(--color-text) 10%, transparent);
	}

	.rail-item[aria-current='page'] {
		color: var(--color-primary);
	}

	.rail-item[aria-current='page'] .rail-indicator {
		background-color: color-mix(in srgb, var(--color-primary) 20%, transparent);
	}

	.rail-label {
		max-inline-size: 80px;
		font-size: 12px;
		line-height: 1.2;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.rail-item[aria-current='page'] .rail-label {
		font-weight: 700;
	}

	@media (max-width: 600px) {
		.nav-rail {
			display: none;
		}
	}
</style>
