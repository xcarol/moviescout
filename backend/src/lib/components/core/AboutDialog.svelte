<script lang="ts">
	import { APP_NAME } from '$lib/constants/app';
	import {
		GITHUB_REPO_URL,
		GOOGLE_PLAY_URL,
		JUSTWATCH_WEB_URL,
		LOGO_ICON_ASSET,
		PRIVACY_POLICY_PATH,
		TERMS_OF_SERVICE_PATH,
		TMDB_LOGO_ASSET,
		TMDB_WEB_URL
	} from '$lib/constants/urls';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import { APP_VERSION } from '$lib/i18n/generated/version';
	import { hasAnalyticsConfigured, openConsentBanner } from '$lib/utils/analytics.svelte';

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

	function close() {
		dialogEl?.close();
	}

	function handleClose() {
		if (dialogEl) {
			dialogEl.returnValue = '';
		}
	}

	function handleCookieSettings() {
		close();
		openConsentBanner();
	}

	const justwatchParts = $derived.by(() => {
		const raw = tw(locale, 'justwatchAttribution');
		const idx = raw.indexOf('JustWatch');
		if (idx === -1) {
			return { before: raw, label: '', after: '' };
		}
		return {
			before: raw.slice(0, idx),
			label: 'JustWatch',
			after: raw.slice(idx + 'JustWatch'.length)
		};
	});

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
	class="about-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<div class="about-body">
		<header class="about-header">
			<img src={LOGO_ICON_ASSET} alt="" width="48" height="48" class="app-icon" />
			<div class="app-meta">
				<h2 id={headingId} class="app-name">{APP_NAME}</h2>
				<p class="app-version">{APP_VERSION}</p>
			</div>
		</header>

		<p class="about-desc">{t(locale, 'aboutDescription')}</p>

		<div class="about-links">
			<p>
				{t(locale, 'aboutGithub')}<a
					class="inline-link"
					href={GITHUB_REPO_URL}
					target="_blank"
					rel="noopener noreferrer">github</a
				>
				<span aria-hidden="true"> • </span>
				<a
					class="inline-link"
					href={GOOGLE_PLAY_URL}
					target="_blank"
					rel="noopener noreferrer">Google Play</a
				>
			</p>

			<p>
				{t(locale, 'privacyDisclaimerPrefix')}<a
					class="inline-link"
					href={PRIVACY_POLICY_PATH}
					onclick={close}>{t(locale, 'privacyDisclaimer')}</a
				>
				<span aria-hidden="true"> • </span>
				<a class="inline-link" href={TERMS_OF_SERVICE_PATH} onclick={close}
					>{t(locale, 'termsOfService')}</a
				>
			</p>

			{#if hasAnalyticsConfigured()}
				<p>
					<button type="button" class="cookie-btn" onclick={handleCookieSettings}>
						{tw(locale, 'cookieSettings')}
					</button>
				</p>
			{/if}
		</div>

		<div class="disclaimer-box">
			<a
				href={TMDB_WEB_URL}
				target="_blank"
				rel="noopener noreferrer"
				aria-label="TMDB"
				class="tmdb-badge-link"
			>
				<img src={TMDB_LOGO_ASSET} alt="" width="20" height="20" />
			</a>
			<p class="disclaimer-text">
				{t(locale, 'apiDisclaimer')}{' '}{justwatchParts.before}{#if justwatchParts.label}<a
						class="inline-link"
						href={JUSTWATCH_WEB_URL}
						target="_blank"
						rel="noopener noreferrer">{justwatchParts.label}</a
					>{/if}{justwatchParts.after}
			</p>
		</div>
	</div>

	<footer class="about-footer">
		<form method="dialog">
			<button type="submit" class="close-action-btn">{t(locale, 'close')}</button>
		</form>
	</footer>
</dialog>

<style>
	.about-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(92vw, 440px);
		max-block-size: 85dvh;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.about-dialog[open] {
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

	.about-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-xl);
		overflow-y: auto;
	}

	.about-header {
		display: flex;
		align-items: center;
		gap: var(--space-lg);
	}

	.app-icon {
		border-radius: var(--radius-sm);
		flex-shrink: 0;
	}

	.app-meta {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
	}

	.app-name {
		font-size: var(--text-title-lg);
		font-weight: 700;
	}

	.app-version {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.about-desc {
		font-size: var(--text-body-md);
		color: var(--color-text);
		line-height: 1.5;
	}

	.about-links {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
	}

	.inline-link {
		color: var(--color-text);
		text-decoration: underline;
	}

	.inline-link:hover {
		color: var(--color-primary);
	}

	.cookie-btn {
		display: inline-flex;
		align-items: center;
		min-block-size: 36px;
		padding: var(--space-xs) 0;
		border: none;
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-md);
		text-decoration: underline;
		cursor: pointer;
	}

	.cookie-btn:hover {
		color: var(--color-primary);
	}

	.disclaimer-box {
		display: flex;
		align-items: flex-start;
		gap: var(--space-sm);
		margin-block-start: var(--space-md);
		padding-block-start: var(--space-md);
		border-block-start: 1px solid var(--color-border);
	}

	.tmdb-badge-link {
		flex-shrink: 0;
		margin-block-start: 2px;
	}

	.disclaimer-text {
		font-size: var(--text-body-sm);
		font-style: italic;
		color: var(--color-text-muted);
		line-height: 1.45;
	}

	.about-footer {
		display: flex;
		justify-content: flex-end;
		padding: var(--space-sm) var(--space-lg) var(--space-lg);
	}

	.close-action-btn {
		min-block-size: 36px;
		padding: var(--space-xs) var(--space-lg);
		border-radius: var(--radius-sm);
		border: none;
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.close-action-btn:hover {
		background-color: var(--color-secondary);
	}
</style>
