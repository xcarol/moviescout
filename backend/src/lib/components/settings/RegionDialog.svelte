<script lang="ts">
	import {
		getCountryOptions,
		t,
		translateCountry,
		type SupportedLocale
	} from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
		manualRegion: string | null;
		detectedRegion: string;
		onSelect: (nextManualRegion: string | null) => void;
	}

	let { locale, manualRegion, detectedRegion, onSelect }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const searchId = `${uid}-search`;
	const radioGroupName = `${uid}-region`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let selected = $state<string | null>(null);
	let searchText = $state('');

	function stripDiacritics(value: string): string {
		return value
			.normalize('NFD')
			.replace(/[\u0300-\u036f]/g, '')
			.toLowerCase();
	}

	const autoLabel = $derived.by(() => {
		const base = t(locale, 'regionAuto');
		if (!detectedRegion) return base;
		const name = translateCountry(detectedRegion, locale);
		return `${base} (${name || detectedRegion})`;
	});

	const countryOptions = $derived(getCountryOptions(locale));

	const showAutoOption = $derived.by(() => {
		const q = stripDiacritics(searchText.trim());
		return !q || stripDiacritics(autoLabel).includes(q);
	});

	const filteredCountries = $derived.by(() => {
		const q = stripDiacritics(searchText.trim());
		if (!q) return countryOptions;
		return countryOptions.filter(
			(opt) =>
				stripDiacritics(opt.name).includes(q) || opt.code.toLowerCase().includes(q)
		);
	});

	export function open() {
		selected = manualRegion;
		searchText = '';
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
		const next = selected;
		close();
		if (next !== manualRegion) {
			onSelect(next);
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
		<h2 id={headingId} class="dialog-title">{t(locale, 'selectRegion')}</h2>
	</header>

	<search class="search-bar">
		<label for={searchId} class="visually-hidden">{t(locale, 'searchRegion')}</label>
		<input
			id={searchId}
			type="search"
			class="search-input"
			placeholder={t(locale, 'searchRegion')}
			bind:value={searchText}
			autocorrect="off"
			autocapitalize="none"
			spellcheck="false"
		/>
	</search>

	<div class="options-list" role="radiogroup" aria-labelledby={headingId}>
		{#if !showAutoOption && filteredCountries.length === 0}
			<p class="empty-msg">{t(locale, 'emptyRegionsFound')}</p>
		{:else}
			{#if showAutoOption}
				<label class="radio-row" class:is-selected={selected === null}>
					<input
						type="radio"
						name={radioGroupName}
						value=""
						checked={selected === null}
						onchange={() => (selected = null)}
					/>
					<span class="radio-label">{autoLabel}</span>
				</label>
			{/if}

			{#each filteredCountries as option (option.code)}
				{@const isSelected = selected === option.code}
				<label class="radio-row" class:is-selected={isSelected}>
					<input
						type="radio"
						name={radioGroupName}
						value={option.code}
						checked={isSelected}
						onchange={() => (selected = option.code)}
					/>
					<span class="radio-label">{option.name}</span>
				</label>
			{/each}
		{/if}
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
		inline-size: min(92vw, 460px);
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

	.search-bar {
		padding: var(--space-sm) var(--space-lg);
		background-color: var(--color-control-panel-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.search-input {
		box-sizing: border-box;
		inline-size: 100%;
		min-block-size: 38px;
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

	.options-list {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		padding: var(--space-sm) var(--space-md);
		overflow-y: auto;
		overscroll-behavior: contain;
		flex: 1 1 auto;
	}

	.empty-msg {
		padding: var(--space-xl);
		text-align: center;
		color: var(--color-text-muted);
	}

	.radio-row {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		min-block-size: 42px;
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
