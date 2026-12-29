<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
		currentUsername: string;
		saving?: boolean;
		onSave: (nextUsername: string) => Promise<boolean>;
	}

	let { locale, currentUsername, saving = false, onSave }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const inputId = `${uid}-input`;

	// eslint-disable-next-line no-control-regex
	const CONTROL_CHARS_REGEX = /[\u0000-\u001F\u007F]/;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let value = $state('');
	let errorMessage = $state<string | null>(null);

	export function open() {
		value = currentUsername;
		errorMessage = null;
		dialogEl?.showModal();
	}

	export function close() {
		dialogEl?.close();
	}

	function handleClose() {
		if (dialogEl) {
			dialogEl.returnValue = '';
		}
		errorMessage = null;
	}

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		if (saving) return;

		const trimmed = value.trim();
		if (trimmed.length === 0 || trimmed.length > 50 || CONTROL_CHARS_REGEX.test(trimmed)) {
			errorMessage = t(locale, 'usernameInvalidError');
			return;
		}

		errorMessage = null;
		const ok = await onSave(trimmed);
		if (ok) {
			close();
		} else {
			errorMessage = t(locale, 'errorMessageGeneric');
		}
	}
</script>

<dialog
	bind:this={dialogEl}
	class="username-dialog"
	closedby="closerequest"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<form class="dialog-body" onsubmit={handleSubmit}>
		<h2 id={headingId} class="dialog-title">{t(locale, 'editUsernameTitle')}</h2>

		<div class="field-group">
			<label for={inputId} class="visually-hidden">{t(locale, 'editUsernameTitle')}</label>
			<!-- svelte-ignore a11y_autofocus -->
			<input
				id={inputId}
				type="text"
				class="text-field"
				maxlength="50"
				placeholder={t(locale, 'editUsernameHint')}
				autofocus
				disabled={saving}
				bind:value
				oninput={() => {
					if (errorMessage) errorMessage = null;
				}}
			/>
			<div class="field-meta">
				{#if errorMessage}
					<span class="field-error" role="alert">{errorMessage}</span>
				{:else}
					<span></span>
				{/if}
				<span class="char-count">{value.length}/50</span>
			</div>
		</div>

		<div class="dialog-actions">
			<button
				type="button"
				class="btn-cancel"
				disabled={saving}
				onclick={() => close()}
			>
				{t(locale, 'cancel')}
			</button>

			<button type="submit" class="btn-save" disabled={saving}>
				{t(locale, 'save')}
			</button>
		</div>
	</form>
</dialog>

<style>
	.username-dialog {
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

	.dialog-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-xl);
	}

	.dialog-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
	}

	.field-group {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
	}

	.text-field {
		box-sizing: border-box;
		inline-size: 100%;
		min-block-size: 46px;
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		font-size: var(--text-body-lg);
		outline: none;
		transition: border-color 150ms ease;
	}

	.text-field:focus {
		border-color: var(--color-primary);
	}

	.text-field:disabled {
		opacity: 0.6;
	}

	.field-meta {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
		min-block-size: 18px;
	}

	.field-error {
		color: var(--color-error);
		font-size: var(--text-body-sm);
	}

	.char-count {
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		flex-shrink: 0;
	}

	.dialog-actions {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: var(--space-sm);
		margin-block-start: var(--space-sm);
		flex-wrap: wrap;
	}

	.btn-cancel,
	.btn-save {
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

	.btn-save {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.btn-save:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}

	.btn-cancel:disabled,
	.btn-save:disabled {
		opacity: 0.6;
		cursor: wait;
	}
</style>
