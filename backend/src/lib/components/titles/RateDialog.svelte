<script lang="ts">
	import { t, type SupportedLocale } from '$lib/i18n';
	import { formatDate } from '$lib/utils/date';

	interface Props {
		locale: SupportedLocale;
		titleName: string;
		initialRate?: number;
		initialDate?: string;
		onSubmit: (rating: number) => Promise<void> | void;
	}

	let {
		locale,
		titleName,
		initialRate = 0,
		initialDate = '',
		onSubmit
	}: Props = $props();

	const uid = $props.id();
	const headingId = `${uid}-heading`;
	const sliderId = `${uid}-slider`;

	let dialogEl: HTMLDialogElement | undefined = $state();
	let rating = $state(1.0);

	const formattedInitialDate = $derived.by(() => {
		if (!initialDate || initialDate.startsWith('1970-01-01')) return '';
		return formatDate(initialDate.slice(0, 10), locale);
	});

	const sliderProgressPercent = $derived(`${((rating - 1) / 9) * 100}%`);

	export function open(currentRate?: number) {
		const seed = currentRate ?? initialRate;
		rating = seed >= 1 ? Math.min(10, Math.round(seed * 2) / 2) : 1.0;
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

	async function submitValue(nextRating: number) {
		close();
		await onSubmit(nextRating);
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
	class="rate-dialog"
	closedby="any"
	aria-labelledby={headingId}
	onclose={handleClose}
>
	<div class="rate-body">
		<h2 id={headingId} class="rate-title">{t(locale, 'rate')} {titleName}</h2>

		<div class="rate-meta">
			<p class="your-rate-line">
				{t(locale, 'your_rate')}: <strong>{rating.toFixed(1)}</strong>
			</p>
			{#if formattedInitialDate}
				<p class="rate-date-line">
					{t(locale, 'rate_date')}: {formattedInitialDate}
				</p>
			{/if}
		</div>

		<div class="stars-row" role="group" aria-label={t(locale, 'your_rate')}>
			{#each Array.from({ length: 10 }, (_, idx) => idx + 1) as starValue (starValue)}
				{@const filled = rating >= starValue}
				{@const half = !filled && rating >= starValue - 0.5}
				<button
					type="button"
					class="star-btn"
					class:is-filled={filled || half}
					aria-label={`${starValue}`}
					onclick={() => (rating = starValue)}
				>
					{#if filled}
						<svg viewBox="0 0 24 24" width="24" height="24" fill="currentColor" aria-hidden="true">
							<path
								d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
							/>
						</svg>
					{:else if half}
						<svg viewBox="0 0 24 24" width="24" height="24" fill="currentColor" aria-hidden="true">
							<path
								d="m22 9.24-7.19-.62L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21 12 17.27 18.18 21l-1.63-7.03L22 9.24zM12 15.4V6.1l1.71 4.04 4.38.38-3.32 2.88 1 4.28L12 15.4z"
							/>
						</svg>
					{:else}
						<svg viewBox="0 0 24 24" width="24" height="24" fill="currentColor" aria-hidden="true">
							<path
								d="m22 9.24-7.19-.62L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21 12 17.27 18.18 21l-1.63-7.03L22 9.24zM12 15.4l-3.76 2.27 1-4.28-3.32-2.88 4.38-.38L12 6.1l1.71 4.04 4.38.38-3.32 2.88 1 4.28L12 15.4z"
							/>
						</svg>
					{/if}
				</button>
			{/each}
		</div>

		<div class="slider-wrap">
			<label for={sliderId} class="visually-hidden">{t(locale, 'your_rate')}</label>
			<input
				id={sliderId}
				type="range"
				min="1"
				max="10"
				step="0.5"
				class="rate-slider"
				style:--slider-progress={sliderProgressPercent}
				value={rating}
				aria-valuetext={rating.toFixed(1)}
				oninput={(e) => (rating = Number(e.currentTarget.value))}
			/>
		</div>

		<div class="rate-actions">
			<button type="button" class="btn-reset" onclick={() => submitValue(0)}>
				{t(locale, 'reset_rate')}
			</button>

			<button type="button" class="btn-submit" onclick={() => submitValue(rating)}>
				{t(locale, 'rate')}
			</button>
		</div>
	</div>
</dialog>

<style>
	.rate-dialog {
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

	.rate-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-lg);
		padding: var(--space-xl);
	}

	.rate-title {
		font-size: var(--text-title-lg);
		font-weight: 700;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.rate-meta {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
	}

	.your-rate-line strong {
		color: var(--color-primary);
		font-variant-numeric: tabular-nums;
	}

	.rate-date-line {
		font-size: var(--text-body-sm);
	}

	.stars-row {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-xxs);
	}

	.star-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 34px;
		block-size: 34px;
		padding: 0;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-subtle);
		cursor: pointer;
		transition:
			color 120ms ease,
			background-color 120ms ease;
	}

	.star-btn:hover {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.star-btn.is-filled {
		color: var(--color-primary);
	}

	.slider-wrap {
		inline-size: 100%;
	}

	.rate-slider {
		--slider-track-size: 6px;
		--slider-thumb-size: 20px;
		--slider-track-color: var(--color-outline);
		--slider-fill-color: var(--color-primary);
		--slider-direction: to right;
		appearance: none;
		inline-size: 100%;
		block-size: 36px;
		margin: 0;
		padding: 0;
		border: 0;
		background: transparent;
		cursor: pointer;
	}

	.rate-slider:dir(rtl) {
		--slider-direction: to left;
	}

	.rate-slider::-webkit-slider-runnable-track {
		block-size: var(--slider-track-size);
		border: 0;
		border-radius: var(--radius-full);
		background: linear-gradient(
			var(--slider-direction),
			var(--slider-fill-color) var(--slider-progress, 0%),
			var(--slider-track-color) var(--slider-progress, 0%)
		);
	}

	.rate-slider::-webkit-slider-thumb {
		-webkit-appearance: none;
		appearance: none;
		inline-size: var(--slider-thumb-size);
		block-size: var(--slider-thumb-size);
		margin-block-start: calc((var(--slider-track-size) - var(--slider-thumb-size)) / 2);
		border: 0;
		border-radius: 50%;
		background: var(--slider-fill-color);
	}

	.rate-slider::-moz-range-track {
		block-size: var(--slider-track-size);
		border: 0;
		border-radius: var(--radius-full);
		background: var(--slider-track-color);
	}

	.rate-slider::-moz-range-progress {
		block-size: var(--slider-track-size);
		border-radius: var(--radius-full);
		background: var(--slider-fill-color);
	}

	.rate-slider::-moz-range-thumb {
		inline-size: var(--slider-thumb-size);
		block-size: var(--slider-thumb-size);
		border: 0;
		border-radius: 50%;
		background: var(--slider-fill-color);
	}

	.rate-slider:focus-visible {
		outline: 2px solid var(--color-primary);
		outline-offset: 4px;
	}

	.rate-actions {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-sm);
		flex-wrap: wrap;
	}

	.btn-reset,
	.btn-submit {
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-full);
		border: none;
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
	}

	.btn-reset {
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
	}

	.btn-reset:hover {
		background-color: var(--color-secondary);
	}

	.btn-submit {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
	}

	.btn-submit:hover {
		background-color: var(--color-primary-hover);
	}
</style>
