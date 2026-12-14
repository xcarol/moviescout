<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
		deleting?: boolean;
		onConfirm: () => Promise<void> | void;
	}

	let { locale, deleting = false, onConfirm }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;

	let dialogEl: HTMLDialogElement | undefined = $state();

	export function open() {
		dialogEl?.showModal();
	}

	export function close() {
		dialogEl?.close();
	}

	function handleClose() {
		if (dialogEl) {
			dialogEl.returnValue = '';
		}
	}
</script>

<dialog
	bind:this={dialogEl}
	class="confirm-dialog"
	closedby="closerequest"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<div class="confirm-body">
		<h2 id={headingId} class="confirm-title">{t(locale, 'deleteAccountConfirmTitle')}</h2>
		<p class="confirm-message">{t(locale, 'deleteAccountConfirmMessage')}</p>

		<div class="confirm-actions">
			<form method="dialog">
				<!-- svelte-ignore a11y_autofocus -->
				<button type="submit" class="btn-cancel" autofocus disabled={deleting}>
					{t(locale, 'cancel')}
				</button>
			</form>

			<button
				type="button"
				class="btn-delete"
				disabled={deleting}
				onclick={() => onConfirm()}
			>
				{t(locale, 'deleteAccount')}
			</button>
		</div>
	</div>
</dialog>

<style>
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

	.btn-cancel,
	.btn-delete {
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.btn-cancel {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.btn-cancel:hover:not(:disabled) {
		background-color: var(--color-secondary);
	}

	.btn-delete {
		background-color: var(--color-destructive);
		color: var(--color-on-error);
	}

	.btn-delete:hover:not(:disabled) {
		background-color: var(--color-error);
	}

	.btn-cancel:disabled,
	.btn-delete:disabled {
		opacity: 0.6;
		cursor: wait;
	}
</style>
