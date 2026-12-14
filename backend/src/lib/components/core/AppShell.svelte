<script lang="ts">
	import type { SupportedLocale } from '$lib/i18n';
	import type { AuthUser } from '$lib/types/user';
	import type { Snippet } from 'svelte';
	import AppDrawer from './AppDrawer.svelte';
	import AppFooter from './AppFooter.svelte';
	import AppTopBar from './AppTopBar.svelte';
	import BottomNavBar from './BottomNavBar.svelte';
	import NavigationRail from './NavigationRail.svelte';

	interface Props {
		locale: SupportedLocale;
		user: AuthUser | null;
		children: Snippet;
	}

	let { locale, user, children }: Props = $props();

	const uid = $props.id();
	const drawerId = `${uid}-drawer`;

	let drawerRef: AppDrawer | undefined = $state();
	let drawerOpen = $state(false);
</script>

<div class="app-shell">
	<AppTopBar
		{locale}
		{user}
		{drawerId}
		{drawerOpen}
		onOpenDrawer={() => drawerRef?.open()}
	/>

	<div class="shell-body">
		<NavigationRail {locale} />

		<div class="shell-content-col">
			<main id="main-content" class="shell-main">
				{@render children()}
			</main>

			{#if !user}
				<AppFooter {locale} />
			{/if}
		</div>
	</div>

	<BottomNavBar {locale} />

	<AppDrawer
		bind:this={drawerRef}
		id={drawerId}
		{locale}
		{user}
		onOpenChange={(open) => (drawerOpen = open)}
	/>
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
