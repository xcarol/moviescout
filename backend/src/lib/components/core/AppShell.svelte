<script lang="ts">
	import type { SupportedLocale } from '$lib/i18n';
	import type { AuthUser, UserProfile } from '$lib/types/user';
	import { setContext, type Snippet } from 'svelte';
	import UserSearchDialog, {
		OPEN_USER_SEARCH_KEY
	} from '../community/UserSearchDialog.svelte';
	import AppDrawer from './AppDrawer.svelte';
	import AppFooter from './AppFooter.svelte';
	import AppTopBar from './AppTopBar.svelte';
	import BottomNavBar from './BottomNavBar.svelte';
	import NavigationRail from './NavigationRail.svelte';

	interface Props {
		locale: SupportedLocale;
		user: AuthUser | null;
		profile: UserProfile | null;
		showCommunityTab: boolean;
		children: Snippet;
	}

	let { locale, user, profile, showCommunityTab, children }: Props = $props();

	const uid = $props.id();
	const drawerId = `${uid}-drawer`;

	let drawerRef: AppDrawer | undefined = $state();
	let userSearchDialog: UserSearchDialog | undefined = $state();
	let drawerOpen = $state(false);

	setContext(OPEN_USER_SEARCH_KEY, () => userSearchDialog?.open());
</script>

<div class="app-shell">
	<AppTopBar
		{locale}
		{user}
		{profile}
		{drawerId}
		{drawerOpen}
		onOpenDrawer={() => drawerRef?.open()}
		onOpenUserSearch={() => userSearchDialog?.open()}
	/>

	<div class="shell-body">
		<NavigationRail {locale} {showCommunityTab} />

		<div class="shell-content-col">
			<main id="main-content" class="shell-main">
				{@render children()}
			</main>

			{#if !user}
				<AppFooter {locale} />
			{/if}
		</div>
	</div>

	<BottomNavBar {locale} {showCommunityTab} />

	<AppDrawer
		bind:this={drawerRef}
		id={drawerId}
		{locale}
		{user}
		onOpenChange={(open) => (drawerOpen = open)}
	/>

	{#if user}
		<UserSearchDialog bind:this={userSearchDialog} {locale} />
	{/if}
</div>

<style>
	.app-shell {
		display: flex;
		flex-direction: column;
		min-block-size: 100dvh;
	}

	.shell-body {
		display: flex;
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.shell-content-col {
		display: flex;
		flex-direction: column;
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.shell-main {
		flex: 1 0 auto;
		min-inline-size: 0;
	}

	@media (max-width: 600px) {
		.app-shell {
			--bottom-nav-offset: 56px;
			padding-block-end: calc(56px + env(safe-area-inset-bottom, 0px));
		}
	}
</style>
