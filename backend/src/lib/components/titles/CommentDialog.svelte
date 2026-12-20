<script lang="ts">
	import { COMMENT_MAX_LENGTH } from '$lib/constants/app';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { TitleComment } from '$lib/types/user';

	interface Props {
		locale: SupportedLocale;
		titleName: string;
		onSave: (comment: string, isPublic: boolean) => Promise<boolean>;
		onDelete?: () => Promise<boolean>;
	}

	let { locale, titleName, onSave, onDelete }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const discardHeadingId = `${uid}-discard-heading`;
	const deleteHeadingId = `${uid}-delete-heading`;
	const visibilitySwitchId = `${uid}-visibility`;
	const counterId = `${uid}-counter`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let discardDialogEl: HTMLDialogElement | undefined = $state();
	let deleteDialogEl: HTMLDialogElement | undefined = $state();
	let textareaEl: HTMLTextAreaElement | undefined = $state();

	let editingComment = $state<TitleComment | null>(null);
	let initialText = $state('');
	let initialIsPublic = $state(false);
	let text = $state('');
	let isPublic = $state(false);
	let saving = $state(false);

	const isEditing = $derived(editingComment !== null);
	const trimmed = $derived(text.trim());
	const hasChanges = $derived(trimmed !== initialText.trim() || isPublic !== initialIsPublic);
	const canSave = $derived(trimmed.length > 0 && trimmed.length <= COMMENT_MAX_LENGTH && hasChanges);
	const hasUnsavedChanges = $derived(isEditing ? hasChanges : trimmed.length > 0);

	export function open(existing?: TitleComment | null) {
		editingComment = existing ?? null;
		initialText = existing?.comment ?? '';
		initialIsPublic = existing?.isPublic ?? false;
		text = initialText;
		isPublic = initialIsPublic;
		saving = false;

		if (dialogEl && !dialogEl.open) {
			dialogEl.showModal();
			queueMicrotask(() => textareaEl?.focus());
		}
	}

	function closeDialog() {
		if (dialogEl?.open) {
			dialogEl.close();
		}
	}

	function handleRequestClose() {
		if (saving) return;
		if (!hasUnsavedChanges) {
			closeDialog();
			return;
		}
		discardDialogEl?.showModal();
	}

	function handleCancel(event: Event) {
		if (saving) {
			event.preventDefault();
			return;
		}
		if (hasUnsavedChanges) {
			event.preventDefault();
			discardDialogEl?.showModal();
		}
	}

	function handleDialogClose() {
		if (dialogEl) dialogEl.returnValue = '';
	}

	function handleConfirmClose(el: HTMLDialogElement | undefined) {
		if (!el) return;
		const value = el.returnValue;
		el.returnValue = '';
		if (el === discardDialogEl && value === 'discard') {
			closeDialog();
		} else if (el === deleteDialogEl && value === 'delete') {
			void performDelete();
		}
	}

	async function handleSubmit() {
		if (!canSave || saving) return;
		saving = true;
		try {
			const ok = await onSave(trimmed, isPublic);
			if (ok) {
				closeDialog();
			}
		} finally {
			saving = false;
		}
	}

	async function performDelete() {
		if (!onDelete || saving) return;
		saving = true;
		try {
			const ok = await onDelete();
			if (ok) {
				closeDialog();
			}
		} finally {
			saving = false;
		}
	}
</script>

<dialog
	bind:this={dialogEl}
	class="comment-dialog"
	closedby="none"
	aria-labelledby={headingId}
	oncancel={handleCancel}
	onclose={handleDialogClose}
>
	<header class="dialog-header">
		<div class="header-left">
			<button
				type="button"
				class="icon-btn"
				aria-label={tw(locale, 'close')}
				disabled={saving}
				onclick={handleRequestClose}
			>
				<svg
					viewBox="0 0 24 24"
					width="22"
					height="22"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					aria-hidden="true"
				>
					<path d="M18 6 6 18M6 6l12 12" />
				</svg>
			</button>

			<h2 id={headingId} class="dialog-title">
				{t(locale, isEditing ? 'editComment' : 'addComment')}
			</h2>
		</div>

		<div class="header-actions">
			{#if isEditing && onDelete}
				<button
					type="button"
					class="icon-btn is-danger"
					aria-label={t(locale, 'deleteComment')}
					title={t(locale, 'deleteComment')}
					disabled={saving}
					onclick={() => deleteDialogEl?.showModal()}
				>
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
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
			{/if}

			<button
				type="button"
				class="save-btn"
				disabled={!canSave || saving}
				onclick={handleSubmit}
			>
				{#if saving}
					<span class="btn-spinner" aria-hidden="true"></span>
				{/if}
				<span>{t(locale, 'save')}</span>
			</button>
		</div>
	</header>

	<div class="dialog-body">
		<div class="title-row">
			<span class="target-title">{titleName}</span>
			<button
				type="button"
				class="clear-btn"
				aria-label={tw(locale, 'close')}
				disabled={!text || saving}
				onclick={() => {
					text = '';
					textareaEl?.focus();
				}}
			>
				<svg
					viewBox="0 0 24 24"
					width="18"
					height="18"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					aria-hidden="true"
				>
					<path d="M18 6 6 18M6 6l12 12" />
				</svg>
			</button>
		</div>

		<div class="textarea-wrap">
			<!-- svelte-ignore a11y_autofocus -->
			<textarea
				bind:this={textareaEl}
				bind:value={text}
				class="comment-textarea"
				placeholder={t(locale, 'writeComment')}
				aria-label={t(locale, 'writeComment')}
				aria-describedby={counterId}
				maxlength={COMMENT_MAX_LENGTH}
				disabled={saving}
				autofocus
			></textarea>
			<div id={counterId} class="char-counter">
				{text.length} / {COMMENT_MAX_LENGTH}
			</div>
		</div>

		<label
			for={visibilitySwitchId}
			class="visibility-card"
			class:is-public={isPublic}
		>
			<span class="visibility-icon" aria-hidden="true">
				{#if isPublic}
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
					>
						<circle cx="12" cy="12" r="10" />
						<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
						<path d="M2 12h20" />
					</svg>
				{:else}
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
					>
						<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
						<path d="M7 11V7a5 5 0 0 1 10 0v4" />
					</svg>
				{/if}
			</span>

			<span class="visibility-text">
				<span class="visibility-title">
					{t(locale, isPublic ? 'publicCommentTitle' : 'privateCommentTitle')}
				</span>
				<span class="visibility-subtitle">
					{t(locale, isPublic ? 'publicCommentSubtitle' : 'privateCommentSubtitle')}
				</span>
			</span>

			<input
				id={visibilitySwitchId}
				type="checkbox"
				role="switch"
				class="app-switch"
				bind:checked={isPublic}
				disabled={saving}
				{...({ switch: '' } as Record<string, string>)}
			/>
		</label>
	</div>
</dialog>

<dialog
	bind:this={discardDialogEl}
	class="confirm-dialog"
	closedby="closerequest"
	aria-labelledby={discardHeadingId}
	onclose={() => handleConfirmClose(discardDialogEl)}
>
	<form method="dialog" class="confirm-body">
		<h2 id={discardHeadingId} class="confirm-title">{t(locale, 'discardChangesTitle')}</h2>
		<p class="confirm-message">{t(locale, 'discardChangesMessage')}</p>
		<div class="confirm-actions">
			<!-- svelte-ignore a11y_autofocus -->
			<button type="submit" value="cancel" class="btn-secondary" autofocus>
				{t(locale, 'cancel')}
			</button>
			<button type="submit" value="discard" class="btn-danger">
				{t(locale, 'discard')}
			</button>
		</div>
	</form>
</dialog>

<dialog
	bind:this={deleteDialogEl}
	class="confirm-dialog"
	closedby="closerequest"
	aria-labelledby={deleteHeadingId}
	onclose={() => handleConfirmClose(deleteDialogEl)}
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
	.comment-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(94vw, 640px);
		block-size: min(82dvh, 560px);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
		overflow: hidden;
	}

	.comment-dialog[open] {
		display: flex;
		flex-direction: column;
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

	.dialog-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
		min-block-size: 56px;
		padding-inline: var(--space-sm) var(--space-md);
		background-color: var(--color-bg);
		border-block-end: 1px solid var(--color-border);
		flex-shrink: 0;
	}

	.header-left,
	.header-actions {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		min-inline-size: 0;
	}

	.dialog-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.icon-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-inline-size: 40px;
		min-block-size: 40px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text);
		cursor: pointer;
		flex-shrink: 0;
	}

	.icon-btn:hover:not(:disabled) {
		background-color: var(--color-surface-elevated);
	}

	.icon-btn.is-danger {
		color: var(--color-error);
	}

	.icon-btn:disabled {
		opacity: 0.45;
		cursor: default;
	}

	.save-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-xs);
		min-block-size: 36px;
		padding: var(--space-xs) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.save-btn:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}

	.save-btn:disabled {
		opacity: 0.45;
		cursor: not-allowed;
	}

	.btn-spinner {
		inline-size: 14px;
		block-size: 14px;
		border-radius: var(--radius-full);
		border: 2px solid color-mix(in srgb, var(--color-on-primary) 30%, transparent);
		border-block-start-color: var(--color-on-primary);
		animation: spin 0.8s linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.dialog-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		flex: 1 1 auto;
		min-block-size: 0;
		padding: var(--space-lg);
	}

	.title-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
	}

	.target-title {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.clear-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-inline-size: 32px;
		min-block-size: 32px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		flex-shrink: 0;
	}

	.clear-btn:hover:not(:disabled) {
		color: var(--color-text);
		background-color: var(--color-surface-elevated);
	}

	.clear-btn:disabled {
		opacity: 0.35;
		cursor: default;
	}

	.textarea-wrap {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
		flex: 1 1 auto;
		min-block-size: 0;
	}

	.comment-textarea {
		flex: 1 1 auto;
		inline-size: 100%;
		min-block-size: 140px;
		box-sizing: border-box;
		padding: var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-bg);
		color: var(--color-text);
		font-family: inherit;
		font-size: var(--text-body-md);
		line-height: 1.5;
		resize: none;
	}

	.comment-textarea:focus {
		outline: 2px solid var(--color-primary);
		outline-offset: -1px;
		border-color: var(--color-primary);
	}

	.comment-textarea::placeholder {
		color: var(--color-text-muted);
	}

	.char-counter {
		text-align: end;
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		font-variant-numeric: tabular-nums;
	}

	.visibility-card {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 55%, var(--color-bg));
		border: 1px solid color-mix(in srgb, var(--color-outline) 45%, transparent);
		cursor: pointer;
	}

	.visibility-card.is-public {
		border-color: color-mix(in srgb, var(--color-primary) 50%, transparent);
	}

	.visibility-icon {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		color: var(--color-text-muted);
		flex-shrink: 0;
	}

	.visibility-card.is-public .visibility-icon {
		color: var(--color-primary);
	}

	.visibility-text {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.visibility-title {
		font-size: var(--text-body-md);
		font-weight: 600;
		color: var(--color-text);
	}

	.visibility-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		line-height: 1.35;
	}

	.app-switch {
		appearance: none;
		-webkit-appearance: none;
		position: relative;
		inline-size: 48px;
		block-size: 28px;
		margin: 0;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		accent-color: var(--color-primary);
		cursor: pointer;
		flex-shrink: 0;
		transition:
			background-color 150ms ease,
			border-color 150ms ease;
	}

	.app-switch::before {
		content: '';
		position: absolute;
		inset-block-start: 50%;
		inset-inline-start: 4px;
		inline-size: 16px;
		block-size: 16px;
		border-radius: var(--radius-full);
		background-color: var(--color-text-muted);
		transform: translateY(-50%);
		transition:
			transform 150ms ease,
			inline-size 150ms ease,
			block-size 150ms ease,
			background-color 150ms ease;
	}

	.app-switch:checked {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.app-switch:checked::before {
		inline-size: 20px;
		block-size: 20px;
		background-color: var(--color-on-primary);
		transform: translate(16px, -50%);
	}

	.app-switch:focus-visible {
		outline: 3px solid var(--color-primary);
		outline-offset: 3px;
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

	@media (max-width: 600px) {
		.comment-dialog {
			inline-size: 100vw;
			block-size: 100dvh;
			max-inline-size: none;
			max-block-size: none;
			border: none;
			border-radius: 0;
		}
	}
</style>
