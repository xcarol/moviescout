<script lang="ts">
	import { SEEN_RATING } from '$lib/constants/app';
	import { t, type SupportedLocale } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists, type TitleActionTarget } from '$lib/stores/user-lists.svelte';
	import NotifyDialog from './NotifyDialog.svelte';
	import RateDialog from './RateDialog.svelte';

	interface Props {
		target: TitleActionTarget;
		locale: SupportedLocale;
		status?: string;
	}

	let { target, locale, status = '' }: Props = $props();

	let rateDialog: RateDialog | undefined = $state();
	let notifyDialog: NotifyDialog | undefined = $state();

	const isLoggedIn = $derived(userLists.isLoggedIn);
	const rateEntry = $derived(userLists.getRateEntry(target.mediaType, target.id));
	const currentRating = $derived(rateEntry?.rating ?? 0);
	const ratedDate = $derived(rateEntry?.ratedDate ?? '');

	const ratingText = $derived(
		currentRating > SEEN_RATING
			? currentRating === 10
				? '10'
				: currentRating.toFixed(1)
			: '-.-'
	);

	const isSeenOnly = $derived(currentRating === SEEN_RATING);
	const isNumericRated = $derived(currentRating > SEEN_RATING);

	function handleOpenRate() {
		if (!isLoggedIn) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return;
		}
		rateDialog?.open(currentRating);
	}

	async function handleToggleSeen() {
		if (!isLoggedIn) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return;
		}
		if (isNumericRated) return;
		const nextRating = isSeenOnly ? 0 : SEEN_RATING;
		await userLists.setTitleRating(target, nextRating, locale);
	}

	async function handleRateSubmit(nextRating: number) {
		const { ok, wasAlreadyNotifying } = await userLists.setTitleRating(
			target,
			nextRating,
			locale
		);
		if (
			ok &&
			nextRating > SEEN_RATING &&
			target.mediaType === 'tv' &&
			status === 'Returning Series' &&
			!wasAlreadyNotifying
		) {
			notifyDialog?.open();
		}
	}
</script>

<div class="user-rate-block">
	<span class="your-rate-kicker">{t(locale, 'your_rate')}</span>

	<div class="rate-buttons-row">
		<button
			type="button"
			class="user-rate-btn"
			class:is-disabled={!isLoggedIn}
			aria-label={`${t(locale, 'your_rate')}: ${ratingText}`}
			onclick={handleOpenRate}
		>
			<svg
				viewBox="0 0 24 24"
				width="28"
				height="28"
				fill="currentColor"
				class="rate-star"
				aria-hidden="true"
			>
				<path
					d="M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
				/>
			</svg>
			<span class="rate-score">{ratingText}</span>
		</button>

		<button
			type="button"
			class="seen-btn"
			class:is-active={isLoggedIn && isSeenOnly}
			class:is-disabled={!isLoggedIn || isNumericRated}
			disabled={isLoggedIn && isNumericRated}
			aria-pressed={isLoggedIn ? isSeenOnly : undefined}
			aria-label={isSeenOnly ? t(locale, 'seen') : t(locale, 'markAsSeen')}
			title={isSeenOnly ? t(locale, 'seen') : t(locale, 'markAsSeen')}
			onclick={handleToggleSeen}
		>
			{#if currentRating > 0}
				<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true">
					<path
						d="m19.77 5.03 1.4 1.4L8.43 19.17l-5.6-5.6 1.4-1.4 4.2 4.2L19.77 5.03m0-2.83L8.43 13.54l-4.2-4.2L0 13.57 8.43 22 24 6.43 19.77 2.2z"
					/>
				</svg>
			{:else}
				<svg viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true">
					<path d="M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z" />
				</svg>
			{/if}
		</button>
	</div>
</div>

{#if isLoggedIn}
	<RateDialog
		bind:this={rateDialog}
		{locale}
		titleName={target.title}
		initialRate={currentRating}
		initialDate={ratedDate}
		onSubmit={handleRateSubmit}
	/>

	{#if target.mediaType === 'tv'}
		<NotifyDialog bind:this={notifyDialog} {locale} tmdbId={target.id} mediaType="tv" />
	{/if}
{/if}

<style>
	.user-rate-block {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		gap: var(--space-xs);
	}

	.your-rate-kicker {
		font-size: var(--text-body-sm);
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		color: var(--color-text);
	}

	.rate-buttons-row {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
	}

	.user-rate-btn {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
		min-block-size: 42px;
		padding: 6px 12px;
		border-radius: var(--radius-sm);
		border: 2px solid var(--color-text-muted);
		background-color: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		transition:
			border-color 150ms ease,
			background-color 150ms ease;
	}

	.user-rate-btn:hover:not(.is-disabled) {
		border-color: var(--color-primary);
		background-color: var(--color-surface);
	}

	.user-rate-btn.is-disabled {
		border-color: var(--color-outline);
		color: var(--color-text-subtle);
		opacity: 0.65;
	}

	.rate-star {
		color: var(--color-primary);
		flex-shrink: 0;
	}

	.user-rate-btn.is-disabled .rate-star {
		color: var(--color-text-subtle);
	}

	.rate-score {
		font-size: 1.25rem;
		font-weight: 700;
		line-height: 1;
		font-variant-numeric: tabular-nums;
	}

	.seen-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-block-size: 42px;
		padding: 10px 14px;
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-text);
		background-color: transparent;
		color: var(--color-text);
		cursor: pointer;
		transition:
			border-color 150ms ease,
			color 150ms ease,
			background-color 150ms ease;
	}

	.seen-btn:hover:not(.is-disabled):not(:disabled) {
		border-color: var(--color-primary);
		background-color: var(--color-surface);
	}

	.seen-btn.is-active {
		border-color: var(--color-primary);
		color: var(--color-primary);
	}

	.seen-btn.is-disabled,
	.seen-btn:disabled {
		border-color: var(--color-outline);
		color: var(--color-text-subtle);
		opacity: 0.55;
		cursor: default;
	}
</style>
