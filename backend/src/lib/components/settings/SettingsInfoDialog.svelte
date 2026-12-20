<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
	}

	export type SettingsInfoTopic = 'providers' | 'profile';

	let { locale }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let topic = $state<SettingsInfoTopic>('providers');

	export function open(nextTopic: SettingsInfoTopic = 'providers') {
		topic = nextTopic;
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
				{#if topic === 'profile'}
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
						<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
						<circle cx="9" cy="7" r="4" />
						<path d="M22 21v-2a4 4 0 0 0-3-3.87" />
						<path d="M16 3.13a4 4 0 0 1 0 7.75" />
					</svg>
				{:else}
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
				{/if}
			</div>
			<div class="header-titles">
				<h2 id={headingId} class="info-title">
					{t(locale, topic === 'profile' ? 'settingsInfoProfileTitle' : 'settingsInfoProvidersTitle')}
				</h2>
				<p class="info-subtitle">
					{t(locale, topic === 'profile' ? 'settingsInfoProfileIntro' : 'settingsInfoProvidersIntro')}
				</p>
			</div>
		</header>

		{#if topic === 'profile'}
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
						<circle cx="18" cy="5" r="3" />
						<circle cx="6" cy="12" r="3" />
						<circle cx="18" cy="19" r="3" />
						<line x1="8.59" x2="15.42" y1="13.51" y2="17.49" />
						<line x1="15.41" x2="8.59" y1="6.51" y2="10.49" />
					</svg>
					<p class="item-copy">
						<strong>{t(locale, 'settingsInfoProfileItem1Title')}:</strong>
						<span> {t(locale, 'settingsInfoProfileItem1Desc')}</span>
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
						<rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
						<path d="M7 11V7a5 5 0 0 1 10 0v4" />
					</svg>
					<p class="item-copy">
						<strong>{t(locale, 'settingsInfoProfileItem2Title')}:</strong>
						<span> {t(locale, 'settingsInfoProfileItem2Desc')}</span>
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
						<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
						<circle cx="9" cy="7" r="4" />
						<path d="M22 21v-2a4 4 0 0 0-3-3.87" />
						<path d="M16 3.13a4 4 0 0 1 0 7.75" />
					</svg>
					<p class="item-copy">
						<strong>{t(locale, 'settingsInfoProfileItem3Title')}:</strong>
						<span> {t(locale, 'settingsInfoProfileItem3Desc')}</span>
					</p>
				</li>
			</ul>
		{:else}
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
		{/if}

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
