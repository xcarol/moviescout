<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import PosterImage from '$lib/components/core/PosterImage.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import ImportStepTile from '$lib/components/import/ImportStepTile.svelte';
	import { IMPORT_UPLOAD_CHUNK_SIZE } from '$lib/constants/app';
	import { t } from '$lib/i18n';
	import type {
		TmdbImportEpisodePayload,
		TmdbImportStage,
		TmdbImportStepResponse,
		TmdbImportTitlePayload
	} from '$lib/types/import';
	import { untrack } from 'svelte';
	import type { PageData } from './$types';

	type ImportState = 'idle' | 'importing' | 'success' | 'error';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	let importState = $state<ImportState>(untrack(() => (data.authError ? 'error' : 'idle')));
	let connecting = $state(false);
	let currentStage = $state<TmdbImportStage | null>(null);
	let watchlistCount = $state<number | null>(null);
	let rateslistCount = $state<number | null>(null);
	let episodesCount = $state<number | null>(null);
	let currentUpload = $state(0);
	let totalUpload = $state(0);
	let errorMessage = $state<string | null>(
		untrack(() => (data.authError ? t(data.locale, 'tmdbImportError') : null))
	);
	let statusAnnouncement = $state('');

	const uid = $props.id();
	const uploadProgressId = `${uid}-upload-progress`;

	const isTmdbConnected = $derived(Boolean(data.tmdbAccount));
	const isSuccess = $derived(importState === 'success');
	const isWatchlistDone = $derived(isSuccess || watchlistCount !== null);
	const isWatchlistActive = $derived(
		importState === 'importing' && !isWatchlistDone && currentStage === 'fetchingWatchlist'
	);
	const isRateslistDone = $derived(isSuccess || rateslistCount !== null);
	const isRateslistActive = $derived(
		importState === 'importing' && !isRateslistDone && currentStage === 'fetchingRateslist'
	);
	const isEpisodesDone = $derived(isSuccess || episodesCount !== null);
	const isEpisodesActive = $derived(
		importState === 'importing' && !isEpisodesDone && currentStage === 'fetchingEpisodes'
	);
	const isUploadDone = $derived(
		isSuccess || (totalUpload > 0 && currentUpload >= totalUpload)
	);
	const isUploadActive = $derived(
		importState === 'importing' && !isUploadDone && currentStage === 'uploadingCloud'
	);

	async function handleLoginTmdb() {
		if (connecting) return;
		connecting = true;
		errorMessage = null;
		try {
			const response = await fetch('/api/user/import/tmdb/auth', {
				method: 'POST'
			});
			if (!response.ok) {
				throw new Error('TMDB auth init failed');
			}
			const payload = (await response.json()) as { authUrl?: string };
			if (!payload.authUrl) {
				throw new Error('Missing auth URL');
			}
			window.location.assign(payload.authUrl);
		} catch {
			importState = 'error';
			errorMessage = t(data.locale, 'tmdbImportError');
			connecting = false;
		}
	}

	async function callImportStep<T extends TmdbImportStepResponse>(
		body: Record<string, unknown>
	): Promise<T> {
		const response = await fetch('/api/user/import/tmdb', {
			method: 'POST',
			headers: { 'content-type': 'application/json' },
			body: JSON.stringify(body)
		});
		if (!response.ok) {
			throw new Error(`Import step failed (${response.status})`);
		}
		return (await response.json()) as T;
	}

	async function handleStartImport() {
		if (importState === 'importing') return;

		importState = 'importing';
		currentStage = 'fetchingWatchlist';
		watchlistCount = null;
		rateslistCount = null;
		episodesCount = null;
		currentUpload = 0;
		totalUpload = 0;
		errorMessage = null;
		statusAnnouncement = '';

		try {
			const watchlistRes = await callImportStep<{
				step: 'watchlist';
				items: TmdbImportTitlePayload[];
			}>({ step: 'watchlist' });
			watchlistCount = watchlistRes.items.length;

			currentStage = 'fetchingRateslist';
			const ratesRes = await callImportStep<{
				step: 'rates';
				items: TmdbImportTitlePayload[];
			}>({ step: 'rates' });
			rateslistCount = ratesRes.items.length;

			currentStage = 'fetchingEpisodes';
			const episodesRes = await callImportStep<{
				step: 'episodes';
				items: TmdbImportEpisodePayload[];
			}>({ step: 'episodes' });
			episodesCount = episodesRes.items.length;

			const ratedKeys = ratesRes.items.map((item) => `${item.mediaType}:${item.tmdbId}`);
			const allTitlesCount = watchlistRes.items.length + ratesRes.items.length;
			const grandTotal = allTitlesCount + episodesRes.items.length;
			currentStage = 'uploadingCloud';
			totalUpload = grandTotal;

			if (grandTotal === 0) {
				await callImportStep<{ step: 'upload'; processed: number; finalized: boolean }>({
					step: 'upload',
					finalize: true
				});
			} else {
				const batches: Array<{
					watchlist?: TmdbImportTitlePayload[];
					rates?: TmdbImportTitlePayload[];
					episodes?: TmdbImportEpisodePayload[];
					ratedKeys?: string[];
				}> = [];

				for (let i = 0; i < ratesRes.items.length; i += IMPORT_UPLOAD_CHUNK_SIZE) {
					batches.push({
						rates: ratesRes.items.slice(i, i + IMPORT_UPLOAD_CHUNK_SIZE)
					});
				}
				for (let i = 0; i < watchlistRes.items.length; i += IMPORT_UPLOAD_CHUNK_SIZE) {
					batches.push({
						watchlist: watchlistRes.items.slice(i, i + IMPORT_UPLOAD_CHUNK_SIZE),
						ratedKeys
					});
				}
				for (let i = 0; i < episodesRes.items.length; i += IMPORT_UPLOAD_CHUNK_SIZE) {
					batches.push({
						episodes: episodesRes.items.slice(i, i + IMPORT_UPLOAD_CHUNK_SIZE)
					});
				}

				let processed = 0;
				for (let idx = 0; idx < batches.length; idx++) {
					const batch = batches[idx];
					const isLast = idx === batches.length - 1;
					const uploadRes = await callImportStep<{
						step: 'upload';
						processed: number;
						finalized: boolean;
					}>({
						step: 'upload',
						...batch,
						finalize: isLast
					});
					processed += uploadRes.processed;
					currentUpload = Math.min(grandTotal, processed);
				}
			}

			importState = 'success';
			statusAnnouncement = t(data.locale, 'tmdbImportSuccess');
			await invalidateAll();
		} catch {
			importState = 'error';
			errorMessage = t(data.locale, 'tmdbImportError');
			statusAnnouncement = t(data.locale, 'tmdbImportError');
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<section class="tmdb-import-page content-container" aria-labelledby="tmdb-import-heading">
	<div class="back-row">
		<a href="/settings" class="back-link">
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
				<path d="m15 18-6-6 6-6" />
			</svg>
			<span>{t(data.locale, 'settings')}</span>
		</a>
	</div>

	<div class="import-body">
		<div class="hero-icon" aria-hidden="true">
			{#if importState === 'success'}
				<svg
					viewBox="0 0 24 24"
					width="88"
					height="88"
					fill="none"
					stroke="currentColor"
					stroke-width="1.6"
					stroke-linecap="round"
					stroke-linejoin="round"
				>
					<path d="M4 14.899A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 2.5 8.242" />
					<path d="m9 15 2 2 4-4" />
				</svg>
			{:else}
				<svg
					viewBox="0 0 24 24"
					width="88"
					height="88"
					fill="none"
					stroke="currentColor"
					stroke-width="1.6"
					stroke-linecap="round"
					stroke-linejoin="round"
				>
					<path d="M12 13v8" />
					<path d="m8 17 4 4 4-4" />
					<path d="M20 16.58A5 5 0 0 0 18 7h-1.26A8 8 0 1 0 4 15.25" />
				</svg>
			{/if}
		</div>

		<h1 id="tmdb-import-heading" class="hero-title">
			{importState === 'success'
				? t(data.locale, 'tmdbImportSuccess')
				: t(data.locale, 'tmdbImportScreenHeader')}
		</h1>

		{#if importState === 'idle'}
			<p class="hero-body">{t(data.locale, 'tmdbImportScreenBody')}</p>
		{/if}

		{#if importState === 'idle' && data.tmdbAccount}
			<div class="account-card">
				<div class="account-avatar">
					<PosterImage
						path={data.tmdbAccount.avatarUrl}
						fallbackType="user"
						alt={data.tmdbAccount.name || data.tmdbAccount.username}
						aspectRatio="1 / 1"
						radius="var(--radius-full)"
						width={40}
						height={40}
					/>
				</div>
				<div class="account-info">
					<span class="account-name">{data.tmdbAccount.name || data.tmdbAccount.username}</span>
					<span class="account-subtitle">{t(data.locale, 'tmdbAccount')}</span>
				</div>
			</div>
		{/if}

		{#if importState === 'importing' || importState === 'success'}
			<div class="steps-card">
				<ImportStepTile
					isActive={isWatchlistActive}
					isCompleted={isWatchlistDone}
					pendingText={t(data.locale, 'watchlistTitle')}
					activeText={t(data.locale, 'tmdbImportDownloadingWatchlist')}
					completedText={t(data.locale, 'tmdbImportWatchlistCount', {
						count: watchlistCount ?? 0
					})}
				/>
				<div class="step-divider" role="separator"></div>
				<ImportStepTile
					isActive={isRateslistActive}
					isCompleted={isRateslistDone}
					pendingText={t(data.locale, 'rateslistTitle')}
					activeText={t(data.locale, 'tmdbImportDownloadingRateslist')}
					completedText={t(data.locale, 'tmdbImportRateslistCount', {
						count: rateslistCount ?? 0
					})}
				/>
				<div class="step-divider" role="separator"></div>
				<ImportStepTile
					isActive={isEpisodesActive}
					isCompleted={isEpisodesDone}
					pendingText={t(data.locale, 'episodes')}
					activeText={t(data.locale, 'tmdbImportDownloadingEpisodes')}
					completedText={t(data.locale, 'tmdbImportEpisodesCount', {
						count: episodesCount ?? 0
					})}
				/>
				<div class="step-divider" role="separator"></div>
				<ImportStepTile
					isActive={isUploadActive}
					isCompleted={isUploadDone}
					pendingText={t(data.locale, 'tmdbImportUploadTitle')}
					activeText={t(data.locale, 'tmdbImportUploading')}
					completedText={t(data.locale, 'tmdbImportUploadedCount', {
						count: totalUpload
					})}
				>
					{#if isUploadActive}
						<label for={uploadProgressId} class="visually-hidden">
							{t(data.locale, 'tmdbImportUploading')}
						</label>
						{#if totalUpload > 0}
							<progress
								id={uploadProgressId}
								class="upload-progress"
								value={currentUpload}
								max={totalUpload}
							></progress>
							<span class="upload-counter">{currentUpload} / {totalUpload}</span>
						{:else}
							<progress id={uploadProgressId} class="upload-progress"></progress>
						{/if}
					{/if}
				</ImportStepTile>
			</div>
		{/if}

		{#if importState === 'error' && errorMessage}
			<p class="error-text" role="alert">{errorMessage}</p>
		{/if}

		<p class="visually-hidden" role="status" aria-live="polite">{statusAnnouncement}</p>

		<div class="actions-block">
			{#if importState === 'idle' || importState === 'error'}
				{#if !isTmdbConnected}
					<button
						type="button"
						class="btn-primary"
						disabled={connecting}
						onclick={handleLoginTmdb}
					>
						<svg
							viewBox="0 0 24 24"
							width="20"
							height="20"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
							aria-hidden="true"
						>
							<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" />
							<polyline points="10 17 15 12 10 7" />
							<line x1="15" x2="3" y1="12" y2="12" />
						</svg>
						<span>{t(data.locale, 'loginToTmdb')}</span>
					</button>
				{:else}
					<p class="consent-text">{t(data.locale, 'tmdbImportConsentText')}</p>
					<button type="button" class="btn-primary" onclick={handleStartImport}>
						{t(data.locale, 'tmdbImportStartButton')}
					</button>
				{/if}
			{:else if importState === 'success'}
				<a href="/settings" class="btn-primary">
					{t(data.locale, 'close')}
				</a>
			{/if}
		</div>
	</div>
</section>

<style>
	.tmdb-import-page {
		display: flex;
		flex-direction: column;
		min-block-size: calc(100dvh - var(--site-header-height) - var(--space-xxl));
		padding-block: var(--space-md) var(--space-xxl);
	}

	.back-row {
		display: flex;
		align-items: center;
	}

	.back-link {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		padding: var(--space-xs) var(--space-sm);
		margin-inline-start: calc(var(--space-sm) * -1);
		border-radius: var(--radius-sm);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		font-weight: 500;
		transition: color 150ms ease, background-color 150ms ease;
	}

	.back-link:hover {
		color: var(--color-text);
		background-color: var(--color-surface);
	}

	.import-body {
		flex: 1 1 auto;
		display: flex;
		flex-direction: column;
		align-items: stretch;
		justify-content: center;
		gap: var(--space-lg);
		padding-block: var(--space-xl);
		max-inline-size: 560px;
		inline-size: 100%;
		margin-inline: auto;
	}

	.hero-icon {
		display: flex;
		justify-content: center;
		color: var(--color-primary);
	}

	.hero-title {
		font-size: 1.5rem;
		font-weight: 700;
		color: var(--color-text);
		text-align: center;
		line-height: 1.25;
	}

	.hero-body {
		font-size: var(--text-body-lg);
		color: var(--color-text-muted);
		text-align: center;
		line-height: 1.55;
	}

	.account-card {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		padding: var(--space-md) var(--space-lg);
		border-radius: var(--radius-chip);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
	}

	.account-avatar {
		inline-size: 40px;
		block-size: 40px;
		border-radius: var(--radius-full);
		overflow: hidden;
		flex-shrink: 0;
		background-color: var(--color-surface-elevated);
	}

	.account-info {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		min-inline-size: 0;
	}

	.account-name {
		font-size: var(--text-title-md);
		font-weight: 600;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.account-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
	}

	.steps-card {
		border-radius: var(--radius-chip);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		padding-block: var(--space-xs);
		overflow: clip;
	}

	.step-divider {
		block-size: 1px;
		background-color: var(--color-border);
	}

	progress.upload-progress {
		--progress-bar-indeterminate-size: 30%;
		--progress-bar-indeterminate-animation-duration: 1.5s;
		appearance: none;
		border: 0 solid;
		overflow: clip;
		container-type: inline-size;
		inline-size: 100%;
		block-size: 6px;
		border-radius: var(--radius-full);
		background: var(--color-surface-elevated);
	}

	progress.upload-progress:dir(rtl) {
		--progress-bar-indeterminate-animation: ms-progress-bar-indeterminate
			var(--progress-bar-indeterminate-animation-duration) infinite linear reverse;
	}

	progress.upload-progress:indeterminate {
		--progress-bar-animation: var(
			--progress-bar-indeterminate-animation,
			ms-progress-bar-indeterminate var(--progress-bar-indeterminate-animation-duration) infinite
				linear
		);
	}

	progress.upload-progress::-webkit-progress-bar {
		background: transparent;
	}

	progress.upload-progress::-webkit-progress-value {
		background: var(--color-primary);
		border-radius: var(--radius-full);
		transition: inline-size 0.3s ease;
		animation: var(--progress-bar-animation, revert-rule);
	}

	progress.upload-progress::-moz-progress-bar {
		background: var(--color-primary);
		border-radius: var(--radius-full);
		transition: inline-size 0.3s ease;
		animation: var(--progress-bar-animation, revert-rule);
	}

	@media (prefers-reduced-motion: reduce) {
		progress.upload-progress {
			--progress-bar-indeterminate-animation-duration: 10s;
		}
	}

	@keyframes -global-ms-progress-bar-indeterminate {
		from,
		to {
			inline-size: var(--progress-bar-indeterminate-size);
			margin-right: auto;
		}
		from {
			translate: -100%;
		}
		to {
			translate: 100cqi;
		}
	}

	.upload-counter {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		font-variant-numeric: tabular-nums;
	}

	.error-text {
		color: var(--color-error);
		font-size: var(--text-body-md);
		text-align: center;
	}

	.actions-block {
		display: flex;
		flex-direction: column;
		align-items: stretch;
		gap: var(--space-md);
		padding-block-start: var(--space-sm);
	}

	.consent-text {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		text-align: center;
		line-height: 1.5;
	}

	.btn-primary {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-block-size: 46px;
		padding-inline: var(--space-xl);
		border: none;
		border-radius: var(--radius-sm);
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-size: var(--text-body-lg);
		font-weight: 700;
		cursor: pointer;
		text-decoration: none;
		transition: background-color 150ms ease;
	}

	.btn-primary:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}

	.btn-primary:disabled {
		opacity: 0.6;
		cursor: wait;
	}
</style>
