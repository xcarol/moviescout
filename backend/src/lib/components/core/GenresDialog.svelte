<script lang="ts">
	import { t, tw, type SupportedLocale } from '$lib/i18n';

	export interface GenreOption {
		id: number;
		name: string;
	}

	interface Props {
		locale: SupportedLocale;
		genres: GenreOption[];
		selectedGenreIds: number[];
		excludeGenres: boolean;
		onChange: (genreIds: number[], exclude: boolean) => void;
	}

	let { locale, genres, selectedGenreIds, excludeGenres, onChange }: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const modeGroupName = `${uid}-mode`;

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

	function toggleGenre(genreId: number, checked: boolean) {
		const set = new Set<number>(selectedGenreIds);
		if (checked) {
			set.add(genreId);
		} else {
			set.delete(genreId);
		}
		onChange(Array.from(set), excludeGenres);
	}

	function setExcludeMode(nextExclude: boolean) {
		if (nextExclude === excludeGenres) return;
		onChange([...selectedGenreIds], nextExclude);
	}

	function clearGenres() {
		if (selectedGenreIds.length === 0) return;
		onChange([], excludeGenres);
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
	class="genres-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<header class="dialog-header">
		<h2 id={headingId} class="dialog-title">{t(locale, 'genres')}</h2>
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

	<div class="dialog-toolbar">
		<fieldset class="mode-segmented">
			<legend class="visually-hidden">{t(locale, 'genres')}</legend>
			<label class="segment-option" class:is-selected={!excludeGenres}>
				<input
					type="radio"
					name={modeGroupName}
					class="visually-hidden"
					checked={!excludeGenres}
					onchange={() => setExcludeMode(false)}
				/>
				<svg
					viewBox="0 0 24 24"
					width="16"
					height="16"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					aria-hidden="true"
				>
					<circle cx="12" cy="12" r="10" />
					<path d="m9 12 2 2 4-4" />
				</svg>
				<span>{t(locale, 'includeGenres')}</span>
			</label>

			<label class="segment-option" class:is-selected={excludeGenres}>
				<input
					type="radio"
					name={modeGroupName}
					class="visually-hidden"
					checked={excludeGenres}
					onchange={() => setExcludeMode(true)}
				/>
				<svg
					viewBox="0 0 24 24"
					width="16"
					height="16"
					fill="none"
					stroke="currentColor"
					stroke-width="2"
					aria-hidden="true"
				>
					<circle cx="12" cy="12" r="10" />
					<path d="m4.9 4.9 14.2 14.2" />
				</svg>
				<span>{t(locale, 'excludeGenres')}</span>
			</label>
		</fieldset>

		<button
			type="button"
			class="clear-btn"
			class:is-active={selectedGenreIds.length > 0}
			disabled={selectedGenreIds.length === 0}
			aria-label={t(locale, 'none')}
			onclick={clearGenres}
		>
			<svg
				viewBox="0 0 24 24"
				width="18"
				height="18"
				fill="none"
				stroke="currentColor"
				stroke-width="2"
				stroke-linecap="round"
				stroke-linejoin="round"
				aria-hidden="true"
			>
				<path d="M13.013 3H2l8 9.46V19l4 2v-8.54l.9-1.055" />
				<path d="m22 3-5 5" />
				<path d="m17 3 5 5" />
			</svg>
		</button>
	</div>

	<div class="genre-list">
		{#each genres as genre (genre.id)}
			{@const isSelected = selectedGenreIds.includes(genre.id)}
			{@const inputId = `${headingId}-genre-${genre.id}`}
			<div class="genre-row">
				<label for={inputId} class="genre-label">{genre.name}</label>
				<input
					id={inputId}
					type="checkbox"
					role="switch"
					class="ms-switch"
					checked={isSelected}
					onchange={(e) => toggleGenre(genre.id, e.currentTarget.checked)}
				/>
			</div>
		{/each}
	</div>
</dialog>

<style>
	.genres-dialog {
		margin: auto;
		padding: 0;
		width: min(92vw, 520px);
		max-height: 85dvh;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.genres-dialog[open] {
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

	.dialog-title {
		font-size: var(--text-title-md);
		font-weight: 700;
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
	}

	.close-btn:hover {
		border-color: var(--color-primary);
	}

	.dialog-toolbar {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		padding: var(--space-md) var(--space-lg);
		border-block-end: 1px solid var(--color-border);
	}

	.mode-segmented {
		display: inline-flex;
		margin: 0;
		padding: 0;
		border: 1px solid var(--color-outline);
		border-radius: var(--radius-full);
		overflow: clip;
		background-color: var(--color-surface-elevated);
	}

	.segment-option {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		min-height: 36px;
		padding: var(--space-xs) var(--space-md);
		font-size: var(--text-body-sm);
		font-weight: 600;
		color: var(--color-text-muted);
		cursor: pointer;
	}

	.segment-option + .segment-option {
		border-inline-start: 1px solid var(--color-outline);
	}

	.segment-option.is-selected {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.segment-option:has(input:focus-visible) {
		outline: 2px solid var(--color-primary);
		outline-offset: -2px;
	}

	.clear-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 40px;
		min-height: 40px;
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-text-subtle);
		cursor: pointer;
		flex-shrink: 0;
	}

	.clear-btn.is-active {
		color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.clear-btn:disabled {
		opacity: 0.45;
		cursor: default;
	}

	.genre-list {
		overflow-y: auto;
		scrollbar-gutter: stable;
		overscroll-behavior: contain;
	}

	.genre-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		padding: var(--space-md) var(--space-lg);
		border-block-end: 1px solid var(--color-border);
	}

	.genre-label {
		flex: 1 1 auto;
		font-size: var(--text-body-md);
		cursor: pointer;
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
