<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
	}

	let { locale }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;

	let dialogEl: HTMLDialogElement | undefined = $state();

	export function open() {
		dialogEl?.showModal();
	}

	function handleClose() {
		if (dialogEl) {
			dialogEl.returnValue = '';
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
	class="info-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<div class="info-body">
		<header class="info-header">
			<div class="header-icon-box" aria-hidden="true">
				<svg
					viewBox="0 0 24 24"
					width="24"
					height="24"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
				>
					<rect width="20" height="15" x="2" y="7" rx="2" ry="2" />
					<polyline points="17 2 12 7 7 2" />
				</svg>
			</div>
			<div class="header-titles">
				<h2 id={headingId} class="info-title">{t(locale, 'settingsInfoProvidersTitle')}</h2>
				<p class="info-subtitle">{t(locale, 'settingsInfoProvidersIntro')}</p>
			</div>
		</header>

		<ul class="info-items">
			<li class="info-item">
				<svg
					viewBox="0 0 24 24"
					width="20"
					height="20"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					class="item-icon"
					aria-hidden="true"
				>
					<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9" />
					<path d="M10.3 21a1.94 1.94 0 0 0 3.4 0" />
				</svg>
				<p class="item-copy">
					<strong>{t(locale, 'settingsInfoProvidersItem1Title')}:</strong>
					<span> {t(locale, 'settingsInfoProvidersItem1Desc')}</span>
				</p>
			</li>

			<li class="info-item">
				<svg
					viewBox="0 0 24 24"
					width="20"
					height="20"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					class="item-icon"
					aria-hidden="true"
				>
					<polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3" />
				</svg>
				<p class="item-copy">
					<strong>{t(locale, 'settingsInfoProvidersItem2Title')}:</strong>
					<span> {t(locale, 'settingsInfoProvidersItem2Desc')}</span>
				</p>
			</li>

			<li class="info-item">
				<svg
					viewBox="0 0 24 24"
					width="20"
					height="20"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					stroke-linecap="round"
					stroke-linejoin="round"
					class="item-icon"
					aria-hidden="true"
				>
					<circle cx="12" cy="12" r="10" />
					<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
					<path d="M2 12h20" />
				</svg>
				<p class="item-copy">
					<strong>{t(locale, 'settingsInfoProvidersItem3Title')}:</strong>
					<span> {t(locale, 'settingsInfoProvidersItem3Desc')}</span>
				</p>
			</li>
		</ul>

		<form method="dialog" class="info-actions">
			<button type="submit" class="understood-btn">{t(locale, 'understood')}</button>
		</form>
	</div>
</dialog>

<style>
	.info-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 480px);
		max-block-size: 85dvh;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-xl);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.info-dialog[open] {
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

	.info-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-xl);
		padding: var(--space-xl);
		overflow-y: auto;
	}

	.info-header {
		display: flex;
		align-items: center;
		gap: var(--space-md);
	}

	.header-icon-box {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 44px;
		block-size: 44px;
		border-radius: var(--radius-chip);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		flex-shrink: 0;
	}

	.header-titles {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		min-inline-size: 0;
	}

	.info-title {
		font-size: var(--text-title-md);
		font-weight: 700;
	}

	.info-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.info-items {
		display: flex;
		flex-direction: column;
		gap: var(--space-lg);
		list-style: none;
		padding: 0;
		margin: 0;
	}

	.info-item {
		display: flex;
		align-items: flex-start;
		gap: var(--space-md);
	}

	.item-icon {
		color: var(--color-primary);
		flex-shrink: 0;
		margin-block-start: 2px;
	}

	.item-copy {
		font-size: var(--text-body-md);
		line-height: 1.45;
		color: var(--color-text-muted);
	}

	.item-copy strong {
		color: var(--color-text);
		font-weight: 700;
	}

	.info-actions {
		display: flex;
		flex-direction: column;
	}

	.understood-btn {
		inline-size: 100%;
		min-block-size: 42px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.understood-btn:hover {
		background-color: var(--color-secondary);
	}
</style>
