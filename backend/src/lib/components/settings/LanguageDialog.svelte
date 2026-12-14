<script lang="ts" module>
	import { t, type ArbMessageKey, type SupportedLocale } from '$lib/i18n';

	const LOCALE_ARB_KEYS: Record<SupportedLocale, ArbMessageKey> = {
		'ca-ES': 'catalan',
		'es-ES': 'spanish',
		'es-419': 'spanishLatam',
		'en-US': 'english',
		'fr-FR': 'french',
		'de-DE': 'german',
		'it-IT': 'italian',
		'pt-BR': 'portugueseBr',
		'pt-PT': 'portuguesePt',
		'eu-ES': 'basque',
		'gl-ES': 'galician'
	};

	export function getLocalizedLanguageName(
		code: SupportedLocale,
		uiLocale: SupportedLocale
	): string {
		const key = LOCALE_ARB_KEYS[code];
		return key ? t(uiLocale, key) : code;
	}
</script>

<script lang="ts">
	import { SUPPORTED_LOCALES } from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
		onSelect: (nextLocale: SupportedLocale) => void;
	}

	let { locale, onSelect }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const radioGroupName = `${uid}-lang`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let selected = $state<SupportedLocale>('en-US');

	export function open() {
		selected = locale;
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

	function handleConfirm() {
		const target = selected;
		close();
		if (target !== locale) {
			onSelect(target);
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
	class="picker-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<header class="dialog-header">
		<h2 id={headingId} class="dialog-title">{t(locale, 'selectLanguage')}</h2>
	</header>

	<div class="options-list" role="radiogroup" aria-labelledby={headingId}>
		{#each SUPPORTED_LOCALES as code (code)}
			{@const isSelected = selected === code}
			<label class="radio-row" class:is-selected={isSelected}>
				<input
					type="radio"
					name={radioGroupName}
					value={code}
					checked={isSelected}
					onchange={() => (selected = code)}
				/>
				<span class="radio-label">{getLocalizedLanguageName(code, locale)}</span>
			</label>
		{/each}
	</div>

	<footer class="dialog-footer">
		<form method="dialog">
			<button type="submit" class="btn-tonal">{t(locale, 'cancel')}</button>
		</form>
		<button type="button" class="btn-filled" onclick={handleConfirm}>
			{t(locale, 'select')}
		</button>
	</footer>
</dialog>

<style>
	.picker-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 440px);
		max-block-size: 80dvh;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.picker-dialog[open] {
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
		padding: var(--space-lg) var(--space-xl) var(--space-md);
		border-block-end: 1px solid var(--color-border);
	}

	.dialog-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
	}

	.options-list {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		padding: var(--space-sm) var(--space-md);
		overflow-y: auto;
		overscroll-behavior: contain;
	}

	.radio-row {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		min-block-size: 44px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-sm);
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.radio-row:hover {
		background-color: var(--color-surface-elevated);
	}

	.radio-row.is-selected .radio-label {
		color: var(--color-primary);
		font-weight: 600;
	}

	.radio-label {
		font-size: var(--text-body-lg);
	}

	.dialog-footer {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: var(--space-sm);
		padding: var(--space-md) var(--space-xl) var(--space-lg);
		border-block-start: 1px solid var(--color-border);
	}

	.btn-tonal,
	.btn-filled {
		min-block-size: 38px;
		padding: var(--space-xs) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.btn-tonal {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.btn-tonal:hover {
		background-color: var(--color-secondary);
	}

	.btn-filled {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.btn-filled:hover {
		background-color: var(--color-primary-hover);
	}
</style>
