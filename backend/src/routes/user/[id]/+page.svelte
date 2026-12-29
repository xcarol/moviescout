<script lang="ts">
	import { goto, invalidateAll } from '$app/navigation';
	import AppErrorView from '$lib/components/core/AppErrorView.svelte';
	import HorizontalRail from '$lib/components/core/HorizontalRail.svelte';
	import PosterImage from '$lib/components/core/PosterImage.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import UsernameDialog from '$lib/components/settings/UsernameDialog.svelte';
	import TitleChip from '$lib/components/titles/TitleChip.svelte';
	import { SITE_URL } from '$lib/constants/urls';
	import { t } from '$lib/i18n';
	import { followingStore } from '$lib/stores/following.svelte';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { processAvatarFile } from '$lib/utils/avatar';
	import type { TitleSummary } from '$lib/types/tmdb';
	import type { UserTitleEntry } from '$lib/types/user';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	let retrying = $state(false);
	let togglingFollow = $state(false);
	let savingUsername = $state(false);
	let updatingAvatar = $state(false);
	let usernameDialog: UsernameDialog | undefined = $state();
	let avatarDialog: HTMLDialogElement | undefined = $state();
	let avatarInput: HTMLInputElement | undefined = $state();

	const profile = $derived(data.userDetails.profile);
	const isSelf = $derived(data.userDetails.isSelf);
	const isPublic = $derived(data.userDetails.isPublic);
	const canViewContent = $derived(profile !== null && (isSelf || isPublic));
	const isFollowing = $derived(followingStore.isFollowing(data.targetUserId));
	const displayName = $derived(profile?.username || t(data.locale, 'anonymousUser'));

	function toTitleSummary(entry: UserTitleEntry): TitleSummary {
		return {
			id: entry.tmdbId,
			mediaType: entry.mediaType,
			title: entry.name,
			originalTitle: entry.name,
			posterPath: entry.posterPath,
			backdropPath: null,
			releaseDate: '',
			voteAverage: entry.voteAverage,
			voteCount: 0,
			overview: '',
			genreIds: []
		};
	}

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

	async function handleFollowToggle() {
		if (togglingFollow) return;
		if (!data.user) {
			await goto(`/login?next=${encodeURIComponent(`/user/${data.targetUserId}`)}`);
			return;
		}
		togglingFollow = true;
		try {
			if (isFollowing) {
				await followingStore.unfollow(data.targetUserId, data.locale);
			} else {
				await followingStore.follow(data.targetUserId, data.locale);
			}
		} finally {
			togglingFollow = false;
		}
	}

	async function handleShareProfile() {
		const url = `${SITE_URL}/user/${data.targetUserId}`;
		if (typeof navigator.share === 'function') {
			try {
				await navigator.share({
					title: displayName,
					url
				});
				return;
			} catch (err) {
				if (err instanceof DOMException && err.name === 'AbortError') return;
			}
		}

		try {
			await navigator.clipboard.writeText(url);
			showSnackBar(t(data.locale, 'copiedToClipboard'));
		} catch {
			if (legacyCopy(url)) {
				showSnackBar(t(data.locale, 'copiedToClipboard'));
			} else {
				showSnackBar(t(data.locale, 'errorMessageGeneric'));
			}
		}
	}

	function openAvatarOptions() {
		if (updatingAvatar) return;
		if (profile?.avatarUrl) {
			avatarDialog?.showModal();
		} else {
			avatarInput?.click();
		}
	}

	async function handleAvatarFileSelected(event: Event) {
		const input = event.currentTarget as HTMLInputElement;
		const file = input.files?.[0];
		input.value = '';
		if (!file || updatingAvatar) return;

		if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type)) {
			showSnackBar(t(data.locale, 'avatarInvalidTypeError'));
			return;
		}

		avatarDialog?.close();
		updatingAvatar = true;
		try {
			const blob = await processAvatarFile(file);
			if (!blob) {
				showSnackBar(t(data.locale, 'avatarTooLargeError'));
				return;
			}

			const ext = blob.type === 'image/jpeg' ? 'jpg' : 'webp';
			const formData = new FormData();
			formData.append('file', blob, `avatar.${ext}`);

			const response = await fetch('/api/user/avatar', {
				method: 'POST',
				body: formData
			});
			const payload = (await response.json().catch(() => ({}))) as { error?: string };

			if (response.ok) {
				showSnackBar(t(data.locale, 'avatarUpdatedSuccess'));
				await invalidateAll();
			} else if (response.status === 413 || payload.error === 'file_too_large') {
				showSnackBar(t(data.locale, 'avatarTooLargeError'));
			} else if (payload.error === 'invalid_type') {
				showSnackBar(t(data.locale, 'avatarInvalidTypeError'));
			} else {
				showSnackBar(t(data.locale, 'avatarUploadError'));
			}
		} catch {
			showSnackBar(t(data.locale, 'avatarInvalidTypeError'));
		} finally {
			updatingAvatar = false;
		}
	}

	async function handleRemoveAvatar() {
		if (updatingAvatar) return;
		avatarDialog?.close();
		updatingAvatar = true;
		try {
			const response = await fetch('/api/user/avatar', { method: 'DELETE' });
			if (response.ok) {
				showSnackBar(t(data.locale, 'avatarRemovedSuccess'));
				await invalidateAll();
			} else {
				showSnackBar(t(data.locale, 'avatarUploadError'));
			}
		} catch {
			showSnackBar(t(data.locale, 'avatarUploadError'));
		} finally {
			updatingAvatar = false;
		}
	}

	async function handleSaveUsername(nextUsername: string): Promise<boolean> {
		if (savingUsername) return false;
		savingUsername = true;
		try {
			const response = await fetch('/api/user/profile', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ username: nextUsername })
			});
			if (!response.ok) return false;
			showSnackBar(t(data.locale, 'usernameUpdatedSuccess'));
			await invalidateAll();
			return true;
		} catch {
			return false;
		} finally {
			savingUsername = false;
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
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<article class="profile-page content-container">
	<header class="profile-header">
		{#if isSelf}
			<button
				type="button"
				class="avatar-edit-trigger"
				aria-label={t(data.locale, 'avatarChangeButton')}
				title={t(data.locale, 'avatarChangeButton')}
				disabled={updatingAvatar}
				onclick={openAvatarOptions}
			>
				<div class="avatar-ring">
					<PosterImage
						path={profile?.avatarUrl || null}
						fallbackType="user"
						alt={profile ? displayName : t(data.locale, 'user')}
						aspectRatio="1 / 1"
						radius="var(--radius-full)"
						width={92}
						height={92}
					/>
				</div>
				{#if updatingAvatar}
					<span class="avatar-loading-overlay" aria-hidden="true">
						<span class="avatar-spinner"></span>
					</span>
				{:else}
					<span class="avatar-camera-badge" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="16"
							height="16"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<path
								d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"
							/>
							<circle cx="12" cy="13" r="3" />
						</svg>
					</span>
				{/if}
			</button>
			<input
				bind:this={avatarInput}
				type="file"
				accept="image/jpeg,image/png,image/webp"
				class="visually-hidden"
				onchange={handleAvatarFileSelected}
			/>
		{:else}
			<div class="avatar-ring">
				<PosterImage
					path={profile?.avatarUrl || null}
					fallbackType="user"
					alt={profile ? displayName : t(data.locale, 'user')}
					aspectRatio="1 / 1"
					radius="var(--radius-full)"
					width={92}
					height={92}
				/>
			</div>
		{/if}

		<div class="profile-name-row" class:is-self={isSelf}>
			<h1 class="profile-name">
				{profile ? displayName : t(data.locale, 'user')}
			</h1>
			{#if isSelf}
				<button
					type="button"
					class="edit-name-btn"
					aria-label={t(data.locale, 'editUsernameTitle')}
					title={t(data.locale, 'editUsernameTitle')}
					disabled={savingUsername}
					onclick={() => usernameDialog?.open()}
				>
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
						<path d="M12 20h9" />
						<path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4Z" />
					</svg>
				</button>
			{/if}
		</div>

		{#if canViewContent}
			<div class="counts-row">
				<div class="count-badge">
					<div class="count-value-row">
						<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true">
							<path
								d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"
							/>
						</svg>
						<span class="count-number">{data.userDetails.watchlistCount}</span>
					</div>
					<span class="count-label">{t(data.locale, 'watchlistTitle')}</span>
				</div>

				<div class="count-badge">
					<div class="count-value-row">
						<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true">
							<path
								d="M20 2H4c-1.1 0-1.99.9-1.99 2L2 22l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zM6 14v-2.47l6.88-6.88c.2-.2.51-.2.71 0l1.77 1.77c.2.2.2.51 0 .71L8.47 14H6zm12 0h-7.5l2-2H18v2z"
							/>
						</svg>
						<span class="count-number">{data.userDetails.rateslistCount}</span>
					</div>
					<span class="count-label">{t(data.locale, 'rateslistTitle')}</span>
				</div>
			</div>
		{/if}

		{#if (!isSelf && (profile !== null || data.user)) || (profile !== null && isPublic)}
			<div class="profile-actions">
				{#if !isSelf && profile !== null}
					<button
						type="button"
						class="follow-btn"
						class:is-following={isFollowing}
						disabled={togglingFollow}
						onclick={handleFollowToggle}
					>
						{#if isFollowing}
							<svg
								viewBox="0 0 24 24"
								width="18"
								height="18"
								fill="none"
								stroke="currentColor"
								stroke-width="2.5"
								stroke-linecap="round"
								stroke-linejoin="round"
								aria-hidden="true"
							>
								<path d="M20 6 9 17l-5-5" />
							</svg>
							<span>{t(data.locale, 'following')}</span>
						{:else}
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
								<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
								<circle cx="9" cy="7" r="4" />
								<line x1="19" x2="19" y1="8" y2="14" />
								<line x1="22" x2="16" y1="11" y2="11" />
							</svg>
							<span>{t(data.locale, 'follow')}</span>
						{/if}
					</button>
				{/if}

				{#if profile !== null && isPublic}
					<button
						type="button"
						class="share-btn"
						aria-label={t(data.locale, 'shareLink')}
						title={t(data.locale, 'shareLink')}
						onclick={handleShareProfile}
					>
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
						<span>{t(data.locale, 'shareLink')}</span>
					</button>
				{/if}
			</div>
		{/if}
	</header>

	<div class="section-divider" role="separator"></div>

	{#if data.hasError}
		<AppErrorView
			title={t(data.locale, 'errorMessageGeneric')}
			message={t(data.locale, 'networkErrorMessage')}
			retryLabel={t(data.locale, 'retry')}
			onRetry={handleRetry}
		/>
	{:else if !canViewContent}
		<div class="private-notice">
			<svg
				viewBox="0 0 24 24"
				width="48"
				height="48"
				fill="none"
				stroke="currentColor"
				stroke-width="1.75"
				stroke-linecap="round"
				stroke-linejoin="round"
				class="lock-icon"
				aria-hidden="true"
			>
				<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
				<path d="M7 11V7a5 5 0 0 1 10 0v4" />
			</svg>
			<p class="private-message">{t(data.locale, 'privateProfileMessage')}</p>
		</div>
	{:else}
		<section class="profile-section">
			<div class="section-heading">
				<svg
					viewBox="0 0 24 24"
					width="18"
					height="18"
					fill="currentColor"
					class="heading-icon"
					aria-hidden="true"
				>
					<path
						d="M16 9V4h1c.55 0 1-.45 1-1s-.45-1-1-1H7c-.55 0-1 .45-1 1s.45 1 1 1h1v5c0 1.66-1.34 3-3 3v2h5.97v7l1 1 1-1v-7H19v-2c-1.66 0-3-1.34-3-3z"
					/>
				</svg>
				<h2 class="section-title">{t(data.locale, 'watchingNow')}</h2>
			</div>

			{#if data.userDetails.pinnedTitles.length === 0}
				<p class="empty-inline">{t(data.locale, 'noWatchingNowTitles')}</p>
			{:else}
				<HorizontalRail title="">
					{#each data.userDetails.pinnedTitles as entry (`${entry.mediaType}-${entry.tmdbId}`)}
						<TitleChip item={toTitleSummary(entry)} locale={data.locale} />
					{/each}
				</HorizontalRail>
			{/if}
		</section>

		<div class="section-divider" role="separator"></div>

		<section class="profile-section">
			<div class="section-heading">
				<svg
					viewBox="0 0 24 24"
					width="18"
					height="18"
					fill="currentColor"
					class="heading-icon"
					aria-hidden="true"
				>
					<path
						d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
					/>
				</svg>
				<h2 class="section-title">{t(data.locale, 'latestRatedTitles')}</h2>
			</div>

			{#if data.userDetails.latestRatedTitles.length === 0}
				<p class="empty-inline">{t(data.locale, 'noRatedTitles')}</p>
			{:else}
				<HorizontalRail title="">
					{#each data.userDetails.latestRatedTitles as entry (`${entry.mediaType}-${entry.tmdbId}`)}
						<TitleChip
							item={toTitleSummary(entry)}
							locale={data.locale}
							friendRating={entry.rating}
							showOwnRating={!isSelf}
						/>
					{/each}
				</HorizontalRail>
			{/if}
		</section>
	{/if}
</article>

{#if isSelf}
	<UsernameDialog
		bind:this={usernameDialog}
		locale={data.locale}
		currentUsername={profile?.username ?? ''}
		saving={savingUsername}
		onSave={handleSaveUsername}
	/>

	<dialog
		bind:this={avatarDialog}
		class="avatar-dialog"
		closedby="closerequest"
		aria-label={t(data.locale, 'avatarChangeButton')}
	>
		<div class="avatar-dialog-body">
			<button
				type="button"
				class="avatar-dialog-option"
				onclick={() => {
					avatarDialog?.close();
					avatarInput?.click();
				}}
			>
				{t(data.locale, 'avatarChangeButton')}
			</button>
			{#if profile?.avatarUrl}
				<button
					type="button"
					class="avatar-dialog-option is-destructive"
					onclick={handleRemoveAvatar}
				>
					{t(data.locale, 'avatarRemoveButton')}
				</button>
			{/if}
			<form method="dialog">
				<button type="submit" class="avatar-dialog-option is-cancel">
					{t(data.locale, 'cancel')}
				</button>
			</form>
		</div>
	</dialog>
{/if}

<style>
	.profile-page {
		display: flex;
		flex-direction: column;
		padding-block: var(--space-lg) var(--space-xxxl);
	}

	.profile-header {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-md);
		padding: var(--space-lg);
		text-align: center;
	}

	.avatar-ring {
		inline-size: 92px;
		block-size: 92px;
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		overflow: hidden;
		flex-shrink: 0;
	}

	.avatar-edit-trigger {
		position: relative;
		display: inline-flex;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		cursor: pointer;
	}

	.avatar-edit-trigger:disabled {
		cursor: wait;
	}

	.avatar-camera-badge {
		position: absolute;
		inset-inline-end: 0;
		inset-block-end: 0;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 28px;
		block-size: 28px;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-bg);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		transition: background-color 150ms ease;
	}

	.avatar-edit-trigger:hover:not(:disabled) .avatar-camera-badge {
		background-color: var(--color-secondary);
	}

	.avatar-loading-overlay {
		position: absolute;
		inset: 0;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		border-radius: var(--radius-full);
		background-color: color-mix(in srgb, var(--color-bg) 65%, transparent);
	}

	.avatar-spinner {
		inline-size: 22px;
		block-size: 22px;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-outline);
		border-block-start-color: var(--color-primary);
		animation: spin 700ms linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.avatar-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 320px);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.avatar-dialog::backdrop {
		background-color: rgba(0, 0, 0, 0.75);
		backdrop-filter: blur(4px);
	}

	.avatar-dialog-body {
		display: flex;
		flex-direction: column;
		padding: var(--space-xs);
	}

	.avatar-dialog-body form {
		display: flex;
		flex-direction: column;
	}

	.avatar-dialog-option {
		inline-size: 100%;
		min-block-size: 48px;
		padding: var(--space-sm) var(--space-lg);
		border: none;
		border-radius: var(--radius-sm);
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-lg);
		font-weight: 500;
		text-align: center;
		cursor: pointer;
	}

	.avatar-dialog-option:hover {
		background-color: var(--color-surface-elevated);
	}

	.avatar-dialog-option.is-destructive {
		color: var(--color-destructive);
	}

	.avatar-dialog-option.is-cancel {
		color: var(--color-text-muted);
	}

	.profile-name-row {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-xxs);
		max-inline-size: 100%;
	}

	.profile-name-row.is-self {
		padding-inline-start: 28px;
	}

	.profile-name {
		font-size: var(--text-title-lg);
		font-weight: 700;
		color: var(--color-text);
	}

	.edit-name-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 28px;
		block-size: 28px;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		flex-shrink: 0;
		transition:
			color 150ms ease,
			background-color 150ms ease;
	}

	.edit-name-btn:hover:not(:disabled) {
		color: var(--color-primary);
		background-color: var(--color-surface-elevated);
	}

	.edit-name-btn:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	.counts-row {
		display: flex;
		flex-wrap: wrap;
		align-items: stretch;
		justify-content: center;
		gap: var(--space-xl);
		margin-block-start: var(--space-xs);
	}

	.count-badge {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-xxs);
		min-inline-size: 120px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 55%, var(--color-bg));
	}

	.count-value-row {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		color: var(--color-primary);
	}

	.count-number {
		font-size: 1.125rem;
		font-weight: 700;
		color: var(--color-text);
		font-variant-numeric: tabular-nums;
	}

	.count-label {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.profile-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		margin-block-start: var(--space-xs);
	}

	.follow-btn,
	.share-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.follow-btn {
		min-inline-size: 164px;
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.follow-btn:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}

	.follow-btn.is-following {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		border: 1px solid var(--color-outline);
	}

	.follow-btn.is-following:hover:not(:disabled) {
		background-color: var(--color-secondary);
	}

	.share-btn {
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		border: 1px solid var(--color-outline);
	}

	.share-btn:hover {
		border-color: var(--color-primary);
	}

	.follow-btn:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	.section-divider {
		block-size: 1px;
		background-color: var(--color-border);
	}

	.private-notice {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: var(--space-md);
		padding: var(--space-xxxl) var(--space-xl);
		text-align: center;
	}

	.lock-icon {
		color: var(--color-text-muted);
	}

	.private-message {
		font-size: var(--text-body-lg);
		color: var(--color-text-muted);
	}

	.profile-section {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding-block: var(--space-md);
	}

	.section-heading {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
	}

	.heading-icon {
		color: var(--color-primary);
		flex-shrink: 0;
	}

	.section-title {
		font-size: var(--text-title-md);
		font-weight: 700;
		color: var(--color-text);
	}

	.empty-inline {
		padding: var(--space-lg);
		text-align: center;
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
	}
</style>
