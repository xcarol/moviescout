<script lang="ts">
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists, type TitleActionTarget } from '$lib/stores/user-lists.svelte';

	interface Props {
		target: TitleActionTarget;
		locale: SupportedLocale;
		status?: string;
		watchlistOnly?: boolean;
		order?: 'card' | 'detail';
		hasComment?: boolean;
		onCommentClick?: () => void;
	}

	let {
		target,
		locale,
		status = '',
		watchlistOnly = false,
		order = 'card',
		hasComment = false,
		onCommentClick
	}: Props = $props();

	const isLoggedIn = $derived(userLists.isLoggedIn);
	const watchlistEntry = $derived(userLists.getWatchlistEntry(target.mediaType, target.id));
	const rateEntry = $derived(userLists.getRateEntry(target.mediaType, target.id));

	const isInWatchlist = $derived(watchlistEntry !== null);
	const isPinned = $derived(Boolean(watchlistEntry?.isPinned));
	const showPin = $derived(!watchlistOnly && isLoggedIn && watchlistEntry !== null);
	const showNotify = $derived(
		!watchlistOnly &&
			isLoggedIn &&
			rateEntry !== null &&
			target.mediaType === 'tv' &&
			status === 'Returning Series'
	);
	const isNotifying = $derived(Boolean(rateEntry?.notifyNewSeasons));

	const watchlistLabel = $derived(
		!isLoggedIn
			? t(locale, 'signInToWatchlist')
			: isInWatchlist
				? tw(locale, 'removeFromWatchlist')
				: tw(locale, 'addToWatchlist')
	);
</script>

{#snippet watchlistBtn()}
	<button
		type="button"
		class="action-icon-btn"
		class:is-watchlist-active={isLoggedIn && isInWatchlist}
		class:is-guest={!isLoggedIn}
		aria-pressed={isLoggedIn ? isInWatchlist : undefined}
		aria-label={watchlistLabel}
		title={watchlistLabel}
		onclick={() => userLists.toggleWatchlist(target, locale)}
	>
		{#if !isLoggedIn}
			<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
				<path
					d="M14.59 8 12 10.59 9.41 8 8 9.41 10.59 12 8 14.59 9.41 16 12 13.41 14.59 16 16 14.59 13.41 12 16 9.41 14.59 8zM12 2C6.47 2 2 6.47 2 12s4.47 10 10 10 10-4.47 10-10S17.53 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8z"
				/>
			</svg>
		{:else}
			<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
				<path
					d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"
				/>
			</svg>
		{/if}
	</button>
{/snippet}

{#snippet pinBtn()}
	{#if showPin}
		<button
			type="button"
			class="action-icon-btn"
			class:is-pin-active={isPinned}
			aria-pressed={isPinned}
			aria-label={isPinned ? t(locale, 'unpin') : t(locale, 'pin')}
			title={isPinned ? t(locale, 'unpin') : t(locale, 'pin')}
			onclick={() => userLists.togglePin(target.mediaType, target.id, locale)}
		>
			{#if isPinned}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M16 9V4h1c.55 0 1-.45 1-1s-.45-1-1-1H7c-.55 0-1 .45-1 1s.45 1 1 1h1v5c0 1.66-1.34 3-3 3v2h5.97v7l1 1 1-1v-7H19v-2c-1.66 0-3-1.34-3-3z"
					/>
				</svg>
			{:else}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M14 4v5c0 1.12.37 2.16 1 3H9c.65-.86 1-1.9 1-3V4h4m3-2H7c-.55 0-1 .45-1 1s.45 1 1 1h1v5c0 1.66-1.34 3-3 3v2h5.97v7l1 1 1-1v-7H19v-2c-1.66 0-3-1.34-3-3V4h1c.55 0 1-.45 1-1s-.45-1-1-1z"
					/>
				</svg>
			{/if}
		</button>
	{/if}
{/snippet}

{#snippet notifyBtn()}
	{#if showNotify}
		<button
			type="button"
			class="action-icon-btn"
			class:is-notify-active={isNotifying}
			aria-pressed={isNotifying}
			aria-label={t(locale, 'notifyTitle')}
			title={t(locale, 'notifyTitle')}
			onclick={() => userLists.toggleNotifyNewSeasons(target.mediaType, target.id, locale)}
		>
			{#if isNotifying}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M7.58 4.08 6.15 2.65C3.75 4.48 2.17 7.3 2.03 10.5h2c.15-2.65 1.51-4.97 3.55-6.42zm12.39 6.42h2c-.15-3.2-1.73-6.02-4.12-7.85l-1.42 1.43c2.02 1.45 3.39 3.77 3.54 6.42zM18 11c0-3.07-1.64-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68C7.63 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2v-5zm-6 11c.14 0 .27-.01.4-.04.65-.14 1.18-.58 1.44-1.18.1-.24.15-.5.15-.78h-4c.01 1.1.9 2 2.01 2z"
					/>
				</svg>
			{:else}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M12 22c1.1 0 2-.9 2-2h-4c0 1.1.9 2 2 2zm6-11c0-3.07-1.63-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68c-.24.06-.47.15-.69.23l1.64 1.64c.18-.02.36-.05.55-.05 2.48 0 4.5 2.02 4.5 4.5v.59l2 2V11zM5.41 3.35 4 4.76l2.81 2.81C6.29 8.57 6 9.74 6 11v5l-2 2v1h14.24l1.74 1.74 1.41-1.41L5.41 3.35zM16 17H8v-6c0-.68.12-1.32.34-1.9L16 16.76V17z"
					/>
				</svg>
			{/if}
		</button>
	{/if}
{/snippet}

{#snippet commentBtn()}
	{#if onCommentClick}
		<button
			type="button"
			class="action-icon-btn"
			class:is-comment-active={isLoggedIn && hasComment}
			class:is-guest={!isLoggedIn}
			aria-label={t(locale, hasComment ? 'editComment' : 'addComment')}
			title={t(locale, hasComment ? 'editComment' : 'addComment')}
			onclick={() => {
				if (!isLoggedIn) {
					showSnackBar(t(locale, 'signInToComment'));
					return;
				}
				onCommentClick();
			}}
		>
			{#if isLoggedIn && hasComment}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path d="M20 2H4c-1.1 0-2 .9-2 2v18l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2z" />
				</svg>
			{:else}
				<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true">
					<path
						d="M20 2H4c-1.1 0-2 .9-2 2v18l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm0 14H6l-2 2V4h16v12z"
					/>
				</svg>
			{/if}
		</button>
	{/if}
{/snippet}

<div class="title-actions">
	{#if order === 'detail'}
		{@render watchlistBtn()}
		{@render pinBtn()}
		{@render notifyBtn()}
		{@render commentBtn()}
	{:else}
		{@render notifyBtn()}
		{@render pinBtn()}
		{@render watchlistBtn()}
	{/if}
</div>

<style>
	.title-actions {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
	}

	.action-icon-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 30px;
		block-size: 30px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		transition:
			color 150ms ease,
			background-color 150ms ease;
	}

	.action-icon-btn:hover {
		background-color: rgba(255, 255, 255, 0.1);
		color: var(--color-text);
	}

	.action-icon-btn.is-guest {
		color: var(--color-text-subtle);
	}

	.action-icon-btn.is-watchlist-active {
		color: var(--color-primary);
	}

	.action-icon-btn.is-pin-active {
		color: var(--color-gold);
	}

	.action-icon-btn.is-notify-active,
	.action-icon-btn.is-comment-active {
		color: var(--color-primary);
	}
</style>
