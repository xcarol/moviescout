<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';
	import type { CommunityUserSummary } from '$lib/types/user';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		user: CommunityUserSummary;
		locale: SupportedLocale;
		onSelect?: () => void;
	}

	let { user, locale, onSelect }: Props = $props();

	const isPrivate = $derived(!user.isPublic);
	const displayName = $derived(user.username || t(locale, 'anonymousUser'));
</script>

<a
	href={`/user/${user.id}`}
	class="user-card"
	class:is-private={isPrivate}
	onclick={() => onSelect?.()}
>
	<div class="user-avatar">
		<PosterImage
			path={user.avatarUrl || null}
			fallbackType="user"
			alt={displayName}
			aspectRatio="1 / 1"
			radius="var(--radius-full)"
			width={72}
			height={72}
		/>
	</div>

	<div class="user-details">
		<p class="user-name">{displayName}</p>
		{#if isPrivate}
			<p class="user-private-row">
				<svg
					viewBox="0 0 24 24"
					width="14"
					height="14"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					aria-hidden="true"
				>
					<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
					<path d="M7 11V7a5 5 0 0 1 10 0v4" />
				</svg>
				<span>{t(locale, 'settingsProfilePrivate')}</span>
			</p>
		{/if}
	</div>
</a>

<style>
	.user-card {
		box-sizing: border-box;
		display: flex;
		align-items: center;
		gap: var(--space-md);
		block-size: 120px;
		padding: var(--space-md);
		background-color: var(--color-surface);
		border-radius: var(--radius-card);
		color: var(--color-text);
		transition: background-color 150ms ease;
	}

	.user-card:hover {
		background-color: var(--color-surface-elevated);
	}

	.user-card:focus-visible {
		outline: 2px solid var(--color-primary);
		outline-offset: -2px;
	}

	.user-card.is-private .user-avatar,
	.user-card.is-private .user-details {
		opacity: 0.6;
	}

	.user-avatar {
		inline-size: 72px;
		block-size: 72px;
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		overflow: hidden;
		flex-shrink: 0;
	}

	.user-details {
		display: flex;
		flex-direction: column;
		justify-content: center;
		gap: var(--space-xs);
		min-inline-size: 0;
		flex: 1 1 auto;
		padding-inline-end: var(--space-sm);
	}

	.user-name {
		font-size: var(--text-title-md);
		font-weight: 700;
		line-height: 1.3;
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: hidden;
		overflow-wrap: anywhere;
	}

	.user-private-row {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}
</style>
