<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import UserCard from '$lib/components/community/UserCard.svelte';
	import { OPEN_USER_SEARCH_KEY } from '$lib/components/community/UserSearchDialog.svelte';
	import AppEmptyState from '$lib/components/core/AppEmptyState.svelte';
	import AppErrorView from '$lib/components/core/AppErrorView.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import { EMPTY_COMMUNITY_ASSET, GOOGLE_PLAY_URL, SITE_URL } from '$lib/constants/urls';
	import { t } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { getContext } from 'svelte';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	const openUserSearch = getContext<(() => void) | undefined>(OPEN_USER_SEARCH_KEY);
	let enablingPublic = $state(false);
	let retrying = $state(false);

	const isLoggedIn = $derived(Boolean(data.user));
	const isPublicProfile = $derived(Boolean(data.profile?.isPublic));

	function legacyCopy(text: string): boolean {
		const previousFocus = document.activeElement as HTMLElement | null;
		const field = Object.assign(document.createElement('textarea'), { value: text });
		field.setAttribute('readonly', '');
		field.style.cssText = 'position:fixed;inset-block-start:0;opacity:0';
		document.body.append(field);
		field.select();
		try {
			return document.execCommand('copy');
		} finally {
			field.remove();
			previousFocus?.focus({ preventScroll: true });
		}
	}

	async function handleEnablePublicProfile() {
		if (enablingPublic) return;
		enablingPublic = true;
		try {
			const response = await fetch('/api/user/profile', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ isPublic: true })
			});
			if (!response.ok) throw new Error('Update failed');
			await invalidateAll();
		} catch {
			showSnackBar(t(data.locale, 'errorMessageGeneric'));
		} finally {
			enablingPublic = false;
		}
	}

	async function handleRetry() {
		if (retrying) return;
		retrying = true;
		try {
			await invalidateAll();
		} finally {
			retrying = false;
		}
	}

	async function handleShareApp() {
		const text =
			`${t(data.locale, 'shareAppMessage')}\n\n` +
			`${SITE_URL}\n\n` +
			`${t(data.locale, 'shareAppGooglePlay')}\n` +
			`${GOOGLE_PLAY_URL}`;

		if (typeof navigator.share === 'function') {
			try {
				await navigator.share({
					title: 'MovieScout',
					text
				});
				return;
			} catch (err) {
				if (err instanceof DOMException && err.name === 'AbortError') return;
			}
		}

		try {
			await navigator.clipboard.writeText(text);
			showSnackBar(t(data.locale, 'copiedToClipboard'));
		} catch {
			if (legacyCopy(text)) {
				showSnackBar(t(data.locale, 'copiedToClipboard'));
			} else {
				showSnackBar(t(data.locale, 'errorMessageGeneric'));
			}
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<section class="following-page" aria-labelledby="following-heading">
	<h1 id="following-heading" class="visually-hidden">{t(data.locale, 'followingTab')}</h1>

	{#if !isLoggedIn}
		<div class="centered-state">
			<AppEmptyState
				imageSrc={EMPTY_COMMUNITY_ASSET}
				title={t(data.locale, 'emptyFollowingGuestTitle')}
				message={t(data.locale, 'emptyFollowingGuestMessage')}
				actionLabel={t(data.locale, 'messageEmptyLogin')}
				actionHref="/login?next=/following"
			/>
			<p class="community-hint">{t(data.locale, 'emptyFollowingCommunityHint')}</p>
		</div>
	{:else if !isPublicProfile}
		<div class="centered-state">
			<div class="banner-card">
				<div class="banner-header">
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
						<circle cx="12" cy="12" r="10" />
						<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
						<path d="M2 12h20" />
					</svg>
					<h2 class="banner-title">{t(data.locale, 'publicProfileTitle')}</h2>
				</div>

				<p class="banner-message">{t(data.locale, 'enablePublicProfileBanner')}</p>

				<div class="banner-actions">
					<button
						type="button"
						class="tonal-btn"
						disabled={enablingPublic}
						onclick={handleEnablePublicProfile}
					>
						{t(data.locale, 'enablePublicProfileButton')}
					</button>
				</div>

				<p class="community-hint">{t(data.locale, 'emptyFollowingCommunityHint')}</p>
			</div>
		</div>
	{:else if data.hasError && data.followingUsers.length === 0}
		<div class="centered-state">
			<AppErrorView
				title={t(data.locale, 'errorMessageGeneric')}
				message={t(data.locale, 'networkErrorMessage')}
				retryLabel={t(data.locale, 'retry')}
				onRetry={handleRetry}
			/>
		</div>
	{:else if data.followingUsers.length === 0}
		<div class="centered-state">
			<AppEmptyState
				imageSrc={EMPTY_COMMUNITY_ASSET}
				title={t(data.locale, 'emptyFollowingList')}
				message={t(data.locale, 'emptyFollowingSearchHint')}
			/>

			{#if openUserSearch}
				<button type="button" class="primary-btn" onclick={() => openUserSearch?.()}>
					<svg
						viewBox="0 0 24 24"
						width="18"
						height="18"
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
					<span>{t(data.locale, 'searchUsers')}</span>
				</button>
			{/if}

			<div class="share-box">
				<p class="share-prompt">{t(data.locale, 'shareAppCommunityPrompt')}</p>
				<div class="banner-actions">
					<button type="button" class="tonal-btn" onclick={handleShareApp}>
						<svg
							viewBox="0 0 24 24"
							width="18"
							height="18"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
							aria-hidden="true"
						>
							<circle cx="18" cy="5" r="3" />
							<circle cx="6" cy="12" r="3" />
							<circle cx="18" cy="19" r="3" />
							<line x1="8.59" x2="15.42" y1="13.51" y2="17.49" />
							<line x1="15.41" x2="8.59" y1="6.51" y2="10.49" />
						</svg>
						<span>{t(data.locale, 'shareAppButton')}</span>
					</button>
				</div>
			</div>
		</div>
	{:else}
		<div class="following-list-container">
			<ul class="users-grid">
				{#each data.followingUsers as user (user.id)}
					<li class="user-item">
						<UserCard {user} locale={data.locale} />
					</li>
				{/each}
			</ul>
		</div>
	{/if}
</section>

<style>
	.following-page {
		display: flex;
		flex-direction: column;
		min-block-size: calc(100dvh - var(--site-header-height));
	}

	.centered-state {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: var(--space-md);
		flex: 1 1 auto;
		max-inline-size: var(--max-content-width);
		inline-size: 100%;
		margin-inline: auto;
		padding: var(--space-lg) var(--space-xl) var(--space-xxl);
		box-sizing: border-box;
	}

	.community-hint {
		max-inline-size: 460px;
		text-align: center;
		font-size: var(--text-body-sm);
		color: color-mix(in srgb, var(--color-text-muted) 85%, transparent);
		line-height: 1.5;
	}

	.banner-card,
	.share-box {
		inline-size: 100%;
		max-inline-size: 520px;
		box-sizing: border-box;
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 55%, var(--color-bg));
		border: 1px solid color-mix(in srgb, var(--color-outline) 60%, transparent);
	}

	.banner-header {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		color: var(--color-text);
	}

	.banner-title {
		font-size: var(--text-title-md);
		font-weight: 700;
	}

	.banner-message,
	.share-prompt {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.banner-actions {
		display: flex;
		justify-content: flex-end;
	}

	.primary-btn,
	.tonal-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.primary-btn {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.primary-btn:hover {
		background-color: var(--color-primary-hover);
	}

	.tonal-btn {
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		border: 1px solid var(--color-outline);
	}

	.tonal-btn:hover:not(:disabled) {
		border-color: var(--color-primary);
	}

	.tonal-btn:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	.following-list-container {
		inline-size: 100%;
		max-inline-size: var(--max-list-width);
		margin-inline: auto;
		box-sizing: border-box;
	}

	.users-grid {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
	}

	.user-item + .user-item {
		border-block-start: 1px solid var(--color-border);
	}

	@media (min-width: 601px) {
		.users-grid {
			display: grid;
			grid-template-columns: repeat(auto-fill, minmax(min(100%, 340px), 1fr));
			gap: var(--space-sm);
			padding: var(--space-sm) var(--space-sm) var(--space-lg);
		}

		.user-item + .user-item {
			border-block-start: none;
		}
	}
</style>
