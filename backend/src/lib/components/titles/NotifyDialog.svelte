<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { MediaType } from '$lib/types/tmdb';

	interface Props {
		locale: SupportedLocale;
		tmdbId: number;
		mediaType: MediaType;
	}

	let { locale, tmdbId, mediaType }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let saving = $state(false);

	export function open() {
		dialogEl?.showModal();
	}

	function close() {
		dialogEl?.close();
	}

	function handleClose() {
		if (dialogEl) {
			dialogEl.returnValue = '';
		}
	}

	async function handleYes() {
		if (saving) return;
		saving = true;
		try {
			await userLists.setNotifyNewSeasons(mediaType, tmdbId, true, locale);
		} finally {
			saving = false;
			close();
		}
	}

	$effect(() => {
		const dialog = dialogEl;
		if (!dialog || 'closedBy' in HTMLDialogElement.prototype) return;

		const isOutside = (e: PointerEvent) => {
			const rect = dialog.getBoundingClientRect();
			return (
				e.clientX < rect.left ||
				e.clientX > rect.right ||
				e.clientY < rect.top ||
				e.clientY > rect.bottom
			);
		};

		let pressedOutside = false;
		const onPointerDown = (e: PointerEvent) => {
			pressedOutside = isOutside(e);
		};
		const onPointerUp = (e: PointerEvent) => {
			if (pressedOutside && isOutside(e)) {
				dialog.close();
			}
			pressedOutside = false;
		};

		dialog.addEventListener('pointerdown', onPointerDown);
		dialog.addEventListener('pointerup', onPointerUp);

		return () => {
			dialog.removeEventListener('pointerdown', onPointerDown);
			dialog.removeEventListener('pointerup', onPointerUp);
		};
	});
</script>

<dialog
	bind:this={dialogEl}
	class="notify-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<div class="notify-body">
		<h2 id={headingId} class="notify-title">{t(locale, 'notifyTitle')}</h2>
		<p class="notify-message">{t(locale, 'notifyMessage')}</p>

		<div class="notify-actions">
			<form method="dialog">
				<button type="submit" class="btn-no" disabled={saving}>{t(locale, 'no')}</button>
			</form>
			<button type="button" class="btn-yes" disabled={saving} onclick={handleYes}>
				{t(locale, 'yes')}
			</button>
		</div>
	</div>
</dialog>

<style>
	.notify-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 400px);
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

	.notify-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-xl);
	}

	.notify-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
	}

	.notify-message {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.notify-actions {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: var(--space-sm);
		margin-block-start: var(--space-xs);
	}

	.btn-no,
	.btn-yes {
		min-block-size: 38px;
		padding: var(--space-xs) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.btn-no {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.btn-no:hover:not(:disabled) {
		background-color: var(--color-secondary);
	}

	.btn-yes {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.btn-yes:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}
</style>
