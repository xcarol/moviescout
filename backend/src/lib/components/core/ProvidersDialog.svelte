<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { RegionProvider } from '$lib/types/tmdb';
	import PosterImage from './PosterImage.svelte';

	interface Props {
		locale: SupportedLocale;
		region: string;
		enabledIds: number[];
		onChange: (enabledIds: number[]) => void;
	}

	let { locale, region, enabledIds, onChange }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const searchInputId = `${uid}-search`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let providers = $state<RegionProvider[]>([]);
	let loadedSignature = $state('');
	let loading = $state(false);
	let saving = $state(false);
	let searchText = $state('');
	let showPromptHint = $state(false);

	function stripDiacritics(value: string): string {
		return value
			.normalize('NFD')
			.replace(/[\u0300-\u036f]/g, '')
			.toLowerCase();
	}

	const filteredProviders = $derived.by(() => {
		const query = stripDiacritics(searchText.trim());
		if (!query) return providers;
		return providers.filter((p) => stripDiacritics(p.providerName).includes(query));
	});

	async function loadCatalogIfNeeded() {
		const sig = `${locale}:${region}`;
		if (loadedSignature === sig && providers.length > 0) return;
		loading = true;
		try {
			const response = await fetch('/api/providers');
			if (!response.ok) return;
			const data = (await response.json()) as {
				providers?: RegionProvider[];
				enabledIds?: number[];
			};
			providers = data.providers ?? [];
			loadedSignature = sig;
			if (Array.isArray(data.enabledIds)) {
				onChange(data.enabledIds);
			}
		} finally {
			loading = false;
		}
	}

	export function open(options?: { promptEmpty?: boolean }) {
		showPromptHint = Boolean(options?.promptEmpty);
		searchText = '';
		dialogEl?.showModal();
		void loadCatalogIfNeeded();
	}

	function close() {
		dialogEl?.close();
	}

	function handleClose() {
		showPromptHint = false;
		if (dialogEl) {
			dialogEl.returnValue = '';
		}
	}

	async function toggleProvider(providerId: number, checked: boolean) {
		const nextSet = new Set<number>(enabledIds);
		if (checked) {
			nextSet.add(providerId);
			showPromptHint = false;
		} else {
			nextSet.delete(providerId);
		}
		const nextEnabled = Array.from(nextSet);
		onChange(nextEnabled);

		saving = true;
		try {
			await fetch('/api/preferences', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					regionProviders: { enabledIds: nextEnabled }
				})
			});
		} finally {
			saving = false;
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
	class="providers-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<header class="dialog-header">
		<div class="title-group">
			<h2 id={headingId} class="dialog-title">{t(locale, 'providersTitle')}</h2>
			<span class="region-badge">{region}</span>
			{#if saving}
				<span class="save-dot" aria-hidden="true"></span>
			{/if}
		</div>
		<button type="button" class="close-btn" aria-label={tw(locale, 'close')} onclick={close}>
			<svg
				viewBox="0 0 24 24"
				width="20"
				height="20"
				fill="none"
				stroke="currentColor"
				stroke-width="2"
				aria-hidden="true"
			>
				<path d="M18 6 6 18M6 6l12 12" />
			</svg>
		</button>
	</header>

	{#if showPromptHint}
		<p class="prompt-banner">{t(locale, 'noProvidersSelectedPrompt')}</p>
	{/if}

	<search class="search-bar">
		<label for={searchInputId} class="visually-hidden">{t(locale, 'searchProvider')}</label>
		<input
			id={searchInputId}
			type="search"
			class="search-input"
			placeholder={t(locale, 'searchProvider')}
			bind:value={searchText}
			autocorrect="off"
			autocapitalize="none"
			spellcheck="false"
		/>
	</search>

	<div class="provider-list">
		{#if loading}
			<div class="state-box" aria-hidden="true">
				<span class="spinner"></span>
			</div>
		{:else if filteredProviders.length === 0}
			<div class="state-box">
				<p class="empty-msg">{t(locale, 'noProvidersAvailable')}</p>
			</div>
		{:else}
			{#each filteredProviders as provider (provider.providerId)}
				{@const isEnabled = enabledIds.includes(provider.providerId)}
				{@const inputId = `${headingId}-prov-${provider.providerId}`}
				<div class="provider-row">
					<label for={inputId} class="provider-label">
						<span class="provider-logo">
							<PosterImage
								path={provider.logoPath}
								fallbackType="provider"
								alt={provider.providerName}
								size={TMDB_IMAGE_SIZE.w45}
								aspectRatio="1 / 1"
								radius="var(--radius-xs)"
								width={30}
								height={30}
								lazy={true}
								decorative={true}
							/>
						</span>
						<span class="provider-name">{provider.providerName}</span>
					</label>

					<input
						id={inputId}
						type="checkbox"
						role="switch"
						class="ms-switch"
						checked={isEnabled}
						onchange={(e) => toggleProvider(provider.providerId, e.currentTarget.checked)}
					/>
				</div>
			{/each}
		{/if}
	</div>
</dialog>

<style>
	.providers-dialog {
		margin: auto;
		padding: 0;
		width: min(92vw, 540px);
		max-height: 85dvh;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.providers-dialog[open] {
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
		gap: var(--space-md);
		padding: var(--space-md) var(--space-lg);
		border-block-end: 1px solid var(--color-border);
	}

	.title-group {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		min-inline-size: 0;
	}

	.dialog-title {
		font-size: var(--text-title-md);
		font-weight: 700;
	}

	.region-badge {
		padding: var(--space-xxs) var(--space-sm);
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-size: var(--text-body-sm);
		font-weight: 700;
	}

	.save-dot {
		width: 8px;
		height: 8px;
		border-radius: var(--radius-full);
		background-color: var(--color-primary);
	}

	.close-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 36px;
		min-height: 36px;
		border: 1px solid var(--color-outline);
		border-radius: var(--radius-sm);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		cursor: pointer;
		flex-shrink: 0;
	}

	.close-btn:hover {
		border-color: var(--color-primary);
	}

	.prompt-banner {
		padding: var(--space-sm) var(--space-lg);
		background-color: var(--color-surface-elevated);
		border-block-end: 1px solid var(--color-border);
		color: var(--color-primary);
		font-size: var(--text-body-sm);
	}

	.search-bar {
		padding: var(--space-sm) var(--space-lg);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.search-input {
		box-sizing: border-box;
		width: 100%;
		min-height: 38px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-text);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: max(1rem, var(--text-body-md));
	}

	.search-input::placeholder {
		color: var(--color-text-muted);
	}

	.provider-list {
		flex: 1 1 auto;
		overflow-y: auto;
		scrollbar-gutter: stable;
		overscroll-behavior: contain;
	}

	.state-box {
		display: flex;
		align-items: center;
		justify-content: center;
		min-height: 160px;
		padding: var(--space-xl);
		text-align: center;
	}

	.empty-msg {
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
	}

	.spinner {
		width: 24px;
		height: 24px;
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

	.provider-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		padding: var(--space-sm) var(--space-lg);
		border-block-end: 1px solid var(--color-border);
	}

	.provider-label {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		flex: 1 1 auto;
		min-inline-size: 0;
		cursor: pointer;
	}

	.provider-logo {
		width: 30px;
		height: 30px;
		flex-shrink: 0;
	}

	.provider-name {
		font-size: var(--text-body-md);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.ms-switch {
		appearance: none;
		position: relative;
		inline-size: 42px;
		block-size: 24px;
		margin: 0;
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		cursor: pointer;
		flex-shrink: 0;
		transition: background-color 150ms ease, border-color 150ms ease;
	}

	.ms-switch::before {
		content: '';
		position: absolute;
		inset-block-start: 2px;
		inset-inline-start: 2px;
		inline-size: 18px;
		block-size: 18px;
		border-radius: var(--radius-full);
		background-color: var(--color-text-muted);
		transition: transform 150ms ease, background-color 150ms ease;
	}

	.ms-switch:checked {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.ms-switch:checked::before {
		transform: translateX(18px);
		background-color: var(--color-on-primary);
	}
</style>
