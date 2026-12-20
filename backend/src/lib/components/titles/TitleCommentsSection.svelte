<script lang="ts">
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import type { TitleComment } from '$lib/types/user';
	import ExpandableText from '../core/ExpandableText.svelte';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		comments: TitleComment[];
		currentUserId: string | null;
		locale: SupportedLocale;
		onAdd: () => void;
		onEdit: (comment: TitleComment) => void;
		onToggleVisibility: (comment: TitleComment) => Promise<void>;
		onDelete: (comment: TitleComment) => Promise<boolean>;
	}

	let {
		comments,
		currentUserId,
		locale,
		onAdd,
		onEdit,
		onToggleVisibility,
		onDelete
	}: Props = $props();

	const uid = $props.id();
	const deleteHeadingId = `${uid}-delete-heading`;

	let deleteDialogEl: HTMLDialogElement | undefined = $state();
	let pendingDelete = $state<TitleComment | null>(null);
	let togglingId = $state<string | null>(null);
	let deleting = $state(false);

	const userComment = $derived(
		currentUserId ? (comments.find((c) => c.userId === currentUserId) ?? null) : null
	);

	function formatDate(iso: string): string {
		if (!iso) return '';
		const parsed = new Date(iso);
		if (Number.isNaN(parsed.getTime())) return '';
		try {
			return new Intl.DateTimeFormat(locale, {
				dateStyle: 'long',
				timeStyle: 'short'
			}).format(parsed);
		} catch {
			return parsed.toISOString().slice(0, 10);
		}
	}

	function handleAddClick() {
		if (!currentUserId) {
			showSnackBar(t(locale, 'signInToComment'));
			return;
		}
		onAdd();
	}

	async function handleToggle(comment: TitleComment) {
		if (togglingId) return;
		togglingId = comment.id;
		try {
			await onToggleVisibility(comment);
		} finally {
			togglingId = null;
		}
	}

	function requestDelete(comment: TitleComment) {
		pendingDelete = comment;
		deleteDialogEl?.showModal();
	}

	async function handleDeleteDialogClose() {
		if (!deleteDialogEl) return;
		const value = deleteDialogEl.returnValue;
		deleteDialogEl.returnValue = '';
		const target = pendingDelete;
		pendingDelete = null;
		if (value === 'delete' && target && !deleting) {
			deleting = true;
			try {
				await onDelete(target);
			} finally {
				deleting = false;
			}
		}
	}
</script>

<div class="comments-section">
	<div class="comments-header">
		<h2 class="comments-heading">
			{t(locale, 'comments')} ({comments.length})
		</h2>

		{#if !userComment}
			<button
				type="button"
				class="header-add-btn"
				aria-label={t(locale, 'addComment')}
				title={t(locale, 'addComment')}
				onclick={handleAddClick}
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
					<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
					<path d="M12 7v6" />
					<path d="M9 10h6" />
				</svg>
			</button>
		{/if}
	</div>

	{#if comments.length === 0}
		<p class="empty-comments">{t(locale, 'noCommentsYet')}</p>
	{:else}
		<ul class="comments-list">
			{#each comments as comment (comment.id)}
				{@const isAuthor = currentUserId !== null && comment.userId === currentUserId}
				{@const authorName = isAuthor ? t(locale, 'you') : comment.username || t(locale, 'user')}
				{@const isToggling = togglingId === comment.id}
				<li class="comment-card" class:is-author={isAuthor}>
					<div class="comment-header">
						<div class="comment-top-row">
							<div class="author-badge">
								<div class="author-avatar">
									<PosterImage
										path={null}
										fallbackType={isAuthor ? 'account' : 'user'}
										alt=""
										aspectRatio="1 / 1"
										radius="var(--radius-full)"
										width={20}
										height={20}
										decorative={true}
									/>
								</div>

								{#if !isAuthor && comment.authorIsPublic}
									<a href={`/user/${comment.userId}`} class="author-name is-link">
										{authorName}
									</a>
								{:else}
									<span class="author-name" class:is-author-text={isAuthor}>
										{authorName}
									</span>
								{/if}

								{#if isAuthor}
									<span class="visibility-badge" class:is-public={comment.isPublic}>
										{#if comment.isPublic}
											<svg
												viewBox="0 0 24 24"
												width="12"
												height="12"
												fill="none"
												stroke="currentColor"
												stroke-width="2"
												aria-hidden="true"
											>
												<circle cx="12" cy="12" r="10" />
												<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
												<path d="M2 12h20" />
											</svg>
											<span>{t(locale, 'publicCommentBadge')}</span>
										{:else}
											<svg
												viewBox="0 0 24 24"
												width="12"
												height="12"
												fill="none"
												stroke="currentColor"
												stroke-width="2"
												aria-hidden="true"
											>
												<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
												<path d="M7 11V7a5 5 0 0 1 10 0v4" />
											</svg>
											<span>{t(locale, 'privateCommentBadge')}</span>
										{/if}
									</span>
								{/if}
							</div>

							{#if isAuthor}
								<div class="comment-actions">
									{#if isToggling}
										<span class="action-spinner" aria-hidden="true"></span>
									{:else}
										<button
											type="button"
											class="comment-action-btn"
											class:is-public-toggle={comment.isPublic}
											aria-label={t(
												locale,
												comment.isPublic ? 'makeCommentPrivate' : 'makeCommentPublic'
											)}
											title={t(
												locale,
												comment.isPublic ? 'makeCommentPrivate' : 'makeCommentPublic'
											)}
											onclick={() => handleToggle(comment)}
										>
											{#if comment.isPublic}
												<svg
													viewBox="0 0 24 24"
													width="18"
													height="18"
													fill="none"
													stroke="currentColor"
													stroke-width="2"
													aria-hidden="true"
												>
													<circle cx="12" cy="12" r="10" />
													<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
													<path d="M2 12h20" />
												</svg>
											{:else}
												<svg
													viewBox="0 0 24 24"
													width="18"
													height="18"
													fill="none"
													stroke="currentColor"
													stroke-width="2"
													aria-hidden="true"
												>
													<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
													<path d="M7 11V7a5 5 0 0 1 10 0v4" />
												</svg>
											{/if}
										</button>
									{/if}

									<button
										type="button"
										class="comment-action-btn"
										aria-label={t(locale, 'editComment')}
										title={t(locale, 'editComment')}
										disabled={isToggling || deleting}
										onclick={() => onEdit(comment)}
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
											<path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z" />
										</svg>
									</button>

									<button
										type="button"
										class="comment-action-btn is-danger"
										aria-label={t(locale, 'deleteComment')}
										title={t(locale, 'deleteComment')}
										disabled={isToggling || deleting}
										onclick={() => requestDelete(comment)}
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
											<path d="M3 6h18" />
											<path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6" />
											<path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2" />
										</svg>
									</button>
								</div>
							{/if}
						</div>

						{#if formatDate(comment.updatedAt)}
							<time class="comment-date" datetime={comment.updatedAt}>
								{formatDate(comment.updatedAt)}
							</time>
						{/if}
					</div>

					<ExpandableText
						text={comment.comment}
						maxLines={3}
						moreLabel={tw(locale, 'showMore')}
						lessLabel={tw(locale, 'showLess')}
					/>
				</li>
			{/each}
		</ul>
	{/if}
</div>

<dialog
	bind:this={deleteDialogEl}
	class="confirm-dialog"
	closedby="closerequest"
	aria-labelledby={deleteHeadingId}
	onclose={handleDeleteDialogClose}
>
	<form method="dialog" class="confirm-body">
		<h2 id={deleteHeadingId} class="confirm-title">{t(locale, 'deleteComment')}</h2>
		<p class="confirm-message">{t(locale, 'deleteCommentConfirm')}</p>
		<div class="confirm-actions">
			<!-- svelte-ignore a11y_autofocus -->
			<button type="submit" value="cancel" class="btn-secondary" autofocus>
				{t(locale, 'cancel')}
			</button>
			<button type="submit" value="delete" class="btn-danger">
				{t(locale, 'delete')}
			</button>
		</div>
	</form>
</dialog>

<style>
	.comments-section {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
	}

	.comments-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
	}

	.comments-heading {
		font-size: var(--text-title-md);
		font-weight: 700;
		color: var(--color-text);
	}

	.header-add-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 36px;
		block-size: 36px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text);
		cursor: pointer;
	}

	.header-add-btn:hover {
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
	}

	.empty-comments {
		padding-block: var(--space-md);
		font-size: var(--text-body-md);
		font-style: italic;
		color: var(--color-text-muted);
	}

	.comments-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
	}

	.comment-card {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-chip);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 55%, var(--color-bg));
		border: 1px solid color-mix(in srgb, var(--color-outline) 35%, transparent);
	}

	.comment-card.is-author {
		border: 1.5px solid color-mix(in srgb, var(--color-primary) 50%, transparent);
	}

	.comment-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
	}

	.comment-top-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
	}

	.author-badge {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		min-inline-size: 0;
		flex: 1 1 auto;
		flex-wrap: wrap;
	}

	.author-avatar {
		inline-size: 20px;
		block-size: 20px;
		border-radius: var(--radius-full);
		overflow: hidden;
		flex-shrink: 0;
	}

	.author-name {
		font-size: 0.8125rem;
		font-weight: 700;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.author-name.is-author-text {
		color: var(--color-primary);
	}

	.author-name.is-link:hover {
		color: var(--color-primary);
		text-decoration: underline;
	}

	.visibility-badge {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xxs);
		padding: var(--space-xxs) var(--space-xs);
		border-radius: var(--radius-xs);
		background-color: var(--color-surface-elevated);
		color: var(--color-text-muted);
		font-size: 0.6875rem;
		font-weight: 600;
		margin-inline-start: var(--space-xs);
	}

	.visibility-badge.is-public {
		background-color: color-mix(in srgb, var(--color-primary) 15%, transparent);
		color: var(--color-primary);
	}

	.comment-actions {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
		flex-shrink: 0;
	}

	.comment-action-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-inline-size: 28px;
		min-block-size: 28px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
	}

	.comment-action-btn:hover:not(:disabled) {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.comment-action-btn.is-public-toggle {
		color: var(--color-primary);
	}

	.comment-action-btn.is-danger {
		color: var(--color-error);
	}

	.comment-action-btn:disabled {
		opacity: 0.5;
		cursor: wait;
	}

	.action-spinner {
		inline-size: 18px;
		block-size: 18px;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-border);
		border-block-start-color: var(--color-primary);
		animation: spin 0.8s linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.comment-date {
		font-size: 0.6875rem;
		color: var(--color-text-muted);
	}

	.confirm-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 420px);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	dialog:modal {
		overscroll-behavior: contain;
	}

	dialog::backdrop {
		overflow: hidden;
		overscroll-behavior: contain;
		background-color: rgba(0, 0, 0, 0.75);
		backdrop-filter: blur(4px);
	}

	.confirm-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-xl);
	}

	.confirm-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
	}

	.confirm-message {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.confirm-actions {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: var(--space-sm);
		margin-block-start: var(--space-sm);
		flex-wrap: wrap;
	}

	.btn-secondary,
	.btn-danger {
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.btn-secondary {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.btn-secondary:hover {
		background-color: var(--color-secondary);
	}

	.btn-danger {
		background-color: var(--color-error);
		color: var(--color-on-error);
	}
</style>
