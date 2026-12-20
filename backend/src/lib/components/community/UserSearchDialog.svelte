<script module lang="ts">
	export const OPEN_USER_SEARCH_KEY = Symbol('openUserSearch');
</script>

<script lang="ts">
	import { EMPTY_COMMUNITY_ASSET } from '$lib/constants/urls';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import type { CommunityUserSummary } from '$lib/types/user';
	import AppEmptyState from '../core/AppEmptyState.svelte';
	import AppErrorView from '../core/AppErrorView.svelte';
	import UserCard from './UserCard.svelte';

	interface Props {
		locale: SupportedLocale;
	}

	let { locale }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let inputEl: HTMLInputElement | undefined = $state();
	let query = $state('');
	let users = $state<CommunityUserSummary[]>([]);
	let loading = $state(false);
	let hasError = $state(false);
	let searchedQuery = $state('');

	let debounceTimer: ReturnType<typeof setTimeout> | null = null;
	let abortController: AbortController | null = null;

	export function open() {
		if (!dialogEl || dialogEl.open) return;
		dialogEl.showModal();
		queueMicrotask(() => inputEl?.focus());
	}

	export function close() {
		dialogEl?.close();
	}

	function cancelPending() {
		if (debounceTimer) {
			clearTimeout(debounceTimer);
			debounceTimer = null;
		}
		if (abortController) {
			abortController.abort();
			abortController = null;
		}
	}

	async function runSearch(raw: string) {
		const trimmed = raw.trim();
		if (!trimmed) {
			cancelPending();
			users = [];
			loading = false;
			hasError = false;
			searchedQuery = '';
			return;
		}

		if (abortController) {
			abortController.abort();
		}
		const controller = new AbortController();
		abortController = controller;
		loading = true;
		hasError = false;

		try {
			const response = await fetch(`/api/users/search?q=${encodeURIComponent(trimmed)}`, {
				signal: controller.signal
			});
			if (!response.ok) throw new Error('Search failed');
			const data = (await response.json()) as { users?: CommunityUserSummary[] };
			if (controller.signal.aborted) return;
			users = Array.isArray(data.users) ? data.users : [];
			searchedQuery = trimmed;
		} catch (err) {
			if (err instanceof DOMException && err.name === 'AbortError') return;
			hasError = true;
			users = [];
			searchedQuery = trimmed;
		} finally {
			if (!controller.signal.aborted) {
				loading = false;
				abortController = null;
			}
		}
	}

	function handleInput() {
		if (debounceTimer) clearTimeout(debounceTimer);
		const trimmed = query.trim();
		if (!trimmed) {
			void runSearch('');
			return;
		}
		loading = true;
		hasError = false;
		debounceTimer = setTimeout(() => {
			void runSearch(trimmed);
		}, 250);
	}

	function handleClear() {
		query = '';
		void runSearch('');
		inputEl?.focus();
	}

	function handleClose() {
		cancelPending();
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

	$effect(() => {
		return () => cancelPending();
	});
</script>

<dialog
	bind:this={dialogEl}
	class="user-search-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<header class="search-header">
		<h2 id={headingId} class="visually-hidden">{t(locale, 'searchUsers')}</h2>

		<button
			type="button"
			class="icon-btn"
			aria-label={tw(locale, 'close')}
			onclick={close}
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
				<path d="M19 12H5" />
				<path d="m12 19-7-7 7-7" />
			</svg>
		</button>

		<!-- svelte-ignore a11y_autofocus -->
		<input
			bind:this={inputEl}
			bind:value={query}
			type="search"
			class="search-input"
			placeholder={t(locale, 'searchUsersPlaceholder')}
			aria-label={t(locale, 'searchUsersPlaceholder')}
			autocomplete="off"
			autocapitalize="none"
			spellcheck="false"
			enterkeyhint="search"
			autofocus
			oninput={handleInput}
		/>

		{#if query.length > 0}
			<button
				type="button"
				class="icon-btn"
				aria-label={tw(locale, 'close')}
				onclick={handleClear}
			>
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
		{/if}
	</header>

	<div class="search-results">
		{#if query.trim().length === 0}
			<div class="prompt-state">
				<svg
					viewBox="0 0 24 24"
					width="64"
					height="64"
					fill="none"
					stroke="currentColor"
					stroke-width="1.5"
					stroke-linecap="round"
					stroke-linejoin="round"
					class="prompt-icon"
					aria-hidden="true"
				>
					<circle cx="10" cy="8" r="4" />
					<path d="M2 20a8 8 0 0 1 11.7-7.1" />
					<circle cx="17.5" cy="17.5" r="3" />
					<path d="m22 22-2.4-2.4" />
				</svg>
				<p class="prompt-text">{t(locale, 'searchUsersPlaceholder')}</p>
			</div>
		{:else if loading}
			<div class="loading-state" role="status" aria-live="polite">
				<span class="spinner" aria-hidden="true"></span>
			</div>
		{:else if hasError}
			<AppErrorView
				title={t(locale, 'errorMessageGeneric')}
				message={t(locale, 'networkErrorMessage')}
				retryLabel={t(locale, 'retry')}
				onRetry={() => void runSearch(query)}
			/>
		{:else if searchedQuery && users.length === 0}
			<AppEmptyState
				imageSrc={EMPTY_COMMUNITY_ASSET}
				title={t(locale, 'noUsersFound')}
			/>
		{:else}
			<ul class="results-list">
				{#each users as user (user.id)}
					<li class="result-row">
						<UserCard {user} {locale} onSelect={close} />
					</li>
				{/each}
			</ul>
		{/if}
	</div>
</dialog>

<style>
	.user-search-dialog {
		margin: auto;
		padding: 0;
		inline-size: min(94vw, 600px);
		block-size: min(80dvh, 640px);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
		overflow: hidden;
	}

	.user-search-dialog[open] {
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

	.search-header {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		min-block-size: 56px;
		padding-inline: var(--space-sm);
		background-color: var(--color-bg);
		border-block-end: 1px solid var(--color-border);
		flex-shrink: 0;
	}

	.search-input {
		flex: 1 1 auto;
		min-inline-size: 0;
		block-size: 44px;
		padding-inline: var(--space-sm);
		border: none;
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-lg);
		outline: none;
	}

	.search-input::placeholder {
		color: var(--color-text-muted);
	}

	.search-input::-webkit-search-cancel-button {
		display: none;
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

	.icon-btn:hover {
		background-color: var(--color-surface-elevated);
	}

	.search-results {
		flex: 1 1 auto;
		min-block-size: 0;
		overflow-y: auto;
	}

	.prompt-state,
	.loading-state {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: var(--space-lg);
		min-block-size: 100%;
		padding: var(--space-xxl);
		text-align: center;
	}

	.prompt-icon {
		color: color-mix(in srgb, var(--color-text-muted) 50%, transparent);
	}

	.prompt-text {
		font-size: var(--text-body-lg);
		color: var(--color-text-muted);
	}

	.spinner {
		inline-size: 32px;
		block-size: 32px;
		border-radius: var(--radius-full);
		border: 3px solid var(--color-border);
		border-block-start-color: var(--color-primary);
		animation: spin 0.8s linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.results-list {
		list-style: none;
		padding: 0;
		margin: 0;
	}

	.result-row + .result-row {
		border-block-start: 1px solid var(--color-border);
	}

	@media (max-width: 600px) {
		.user-search-dialog {
			inline-size: 100vw;
			block-size: 100dvh;
			max-inline-size: none;
			max-block-size: none;
			border: none;
			border-radius: 0;
		}
	}
</style>
