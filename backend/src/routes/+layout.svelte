<script lang="ts">
	import '$lib/styles/tokens.css';
	import '$lib/styles/global.css';
	import { afterNavigate } from '$app/navigation';
	import { page } from '$app/state';
	import AppFooter from '$lib/components/core/AppFooter.svelte';
	import AppHeader from '$lib/components/core/AppHeader.svelte';
	import AppShell from '$lib/components/core/AppShell.svelte';
	import ConsentBanner from '$lib/components/core/ConsentBanner.svelte';
	import SnackBar from '$lib/components/core/SnackBar.svelte';
	import { followingStore } from '$lib/stores/following.svelte';
	import { hydrateLastSearchQuery } from '$lib/stores/search-state.svelte';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import { initAnalytics, trackPageView } from '$lib/utils/analytics.svelte';
	import { onMount, tick, untrack, type Snippet } from 'svelte';
	import type { LayoutData } from './$types';

	interface Props {
		data: LayoutData;
		children: Snippet;
	}

	let { data, children }: Props = $props();

	untrack(() => {
		userLists.hydrate({
			user: data.user,
			watchlist: data.watchlist,
			rateslist: data.rateslist,
			episodeRatings: data.episodeRatings
		});
		followingStore.hydrate(data.user?.id ?? null, data.followingIds);
	});

	$effect(() => {
		userLists.hydrate({
			user: data.user,
			watchlist: data.watchlist,
			rateslist: data.rateslist,
			episodeRatings: data.episodeRatings
		});
		followingStore.hydrate(data.user?.id ?? null, data.followingIds);
	});

	const isLanding = $derived(page.url.pathname === '/' && !data.user);

	onMount(() => {
		hydrateLastSearchQuery();
		initAnalytics();
	});

	afterNavigate(({ from, to }) => {
		if (from && to) {
			tick().then(() => trackPageView(to.url, document.title));
		}
	});
</script>

{#if isLanding}
	<AppHeader locale={data.locale} region={data.region} />

	<main id="main-content">
		{@render children()}
	</main>

	<AppFooter locale={data.locale} />
{:else}
	<AppShell
		locale={data.locale}
		user={data.user}
		profile={data.profile}
		showCommunityTab={data.showCommunityTab}
	>
		{@render children()}
	</AppShell>
{/if}

<SnackBar locale={data.locale} hasBottomNav={!isLanding} />
<ConsentBanner locale={data.locale} hasBottomNav={!isLanding} />
