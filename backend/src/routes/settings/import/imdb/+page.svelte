<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import { t } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import type { ImdbImportMode, ImdbParsedRow, ImdbRowStatus } from '$lib/types/import';
	import { parseImdbCsvBuffer } from '$lib/utils/imdb-csv';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	let fileInputEl: HTMLInputElement | undefined = $state();
	let selectedFileName = $state('');
	let rows = $state<ImdbParsedRow[]>([]);
	let statuses = $state<ImdbRowStatus[]>([]);
	let isRateList = $state(false);
	let operationInProgress = $state(false);
	let activeIndex = $state(-1);
	let isDragging = $state(false);
	let dragDepth = $state(0);
	let statusAnnouncement = $state('');
	let abortController: AbortController | null = null;

	const uid = $props.id();
	const fileInputId = `${uid}-csv-file`;
	const tableCaptionId = `${uid}-table-caption`;
	const progressId = `${uid}-progress`;

	const totalCount = $derived(rows.length);
	const successCount = $derived(statuses.filter((status) => status === 'success').length);
	const processedCount = $derived(
		statuses.filter((status) => status === 'success' || status === 'failed').length
	);
	const canImportWatchlist = $derived(
		selectedFileName.length > 0 && rows.length > 0 && !isRateList && !operationInProgress
	);
	const canImportRateslist = $derived(
		selectedFileName.length > 0 && rows.length > 0 && isRateList && !operationInProgress
	);

	async function loadCsvFile(file: File | undefined | null) {
		if (!file || operationInProgress) return;
		try {
			const buffer = await file.arrayBuffer();
			const parsed = await parseImdbCsvBuffer(buffer);
			selectedFileName = file.name;
			rows = parsed.rows;
			isRateList = parsed.isRateList;
			statuses = parsed.rows.map(() => 'pending');
			activeIndex = -1;
			statusAnnouncement = '';
		} catch {
			showSnackBar(t(data.locale, 'errorMessageGeneric'));
		}
	}

	function handleFileChange(event: Event) {
		const input = event.currentTarget as HTMLInputElement;
		const file = input.files?.[0];
		void loadCsvFile(file);
		input.value = '';
	}

	function handleDragEnter(event: DragEvent) {
		if (operationInProgress) return;
		event.preventDefault();
		dragDepth += 1;
		isDragging = true;
	}

	function handleDragOver(event: DragEvent) {
		if (operationInProgress) return;
		event.preventDefault();
		if (event.dataTransfer) {
			event.dataTransfer.dropEffect = 'copy';
		}
	}

	function handleDragLeave(event: DragEvent) {
		if (operationInProgress) return;
		event.preventDefault();
		dragDepth = Math.max(0, dragDepth - 1);
		if (dragDepth === 0) {
			isDragging = false;
		}
	}

	function handleDrop(event: DragEvent) {
		if (operationInProgress) return;
		event.preventDefault();
		dragDepth = 0;
		isDragging = false;
		const file = event.dataTransfer?.files?.[0];
		if (file) {
			void loadCsvFile(file);
		}
	}

	function resetSelection() {
		if (operationInProgress) return;
		selectedFileName = '';
		rows = [];
		statuses = [];
		isRateList = false;
		activeIndex = -1;
		statusAnnouncement = '';
		if (fileInputEl) {
			fileInputEl.value = '';
		}
	}

	function cancelImport() {
		abortController?.abort();
		abortController = null;
	}

	async function startImport(mode: ImdbImportMode) {
		if (operationInProgress || rows.length === 0) return;

		operationInProgress = true;
		statusAnnouncement = '';
		const controller = new AbortController();
		abortController = controller;
		let succeededInRun = 0;

		try {
			for (let i = 0; i < rows.length; i++) {
				if (controller.signal.aborted) break;

				activeIndex = i;
				statuses[i] = 'active';
				const row = rows[i];

				try {
					const response = await fetch('/api/user/import/imdb', {
						method: 'POST',
						headers: { 'content-type': 'application/json' },
						signal: controller.signal,
						body: JSON.stringify({
							imdbId: row.imdbId,
							mode,
							rating: mode === 'rates' ? row.rating : null,
							ratedDate: mode === 'rates' ? row.ratedDate : null
						})
					});

					if (controller.signal.aborted) {
						statuses[i] = 'pending';
						break;
					}

					if (!response.ok) {
						statuses[i] = 'failed';
					} else {
						const payload = (await response.json()) as { status?: string };
						if (payload.status === 'success') {
							statuses[i] = 'success';
							succeededInRun += 1;
						} else {
							statuses[i] = 'failed';
						}
					}
				} catch (err) {
					if (err instanceof DOMException && err.name === 'AbortError') {
						statuses[i] = 'pending';
						break;
					}
					statuses[i] = 'failed';
				}
			}
		} finally {
			activeIndex = -1;
			operationInProgress = false;
			abortController = null;
			statusAnnouncement = `${succeededInRun} / ${rows.length} ${t(data.locale, 'titles')}`;
			if (succeededInRun > 0) {
				await invalidateAll();
			}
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

<section class="import-page content-container" aria-labelledby="imdb-import-heading">
	<h1 id="imdb-import-heading" class="visually-hidden">{t(data.locale, 'imdbImport')}</h1>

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

	<div class="import-panel">
		<input
			bind:this={fileInputEl}
			id={fileInputId}
			type="file"
			accept=".csv,text/csv"
			class="visually-hidden"
			disabled={operationInProgress}
			onchange={handleFileChange}
		/>

		<div class="picker-row">
			<button
				type="button"
				class="btn btn-outlined"
				disabled={operationInProgress}
				onclick={() => fileInputEl?.click()}
			>
				{t(data.locale, 'select')}
			</button>

			<div
				class="file-dropzone"
				class:is-dragging={isDragging}
				class:is-disabled={operationInProgress}
				role="group"
				aria-label={t(data.locale, 'imdbImportHint')}
				ondragenter={handleDragEnter}
				ondragover={handleDragOver}
				ondragleave={handleDragLeave}
				ondrop={handleDrop}
			>
				<label for={fileInputId} class="dropzone-label">
					{#if selectedFileName}
						<span class="file-name">{selectedFileName}</span>
					{:else}
						<span class="file-placeholder">{t(data.locale, 'imdbImportHint')}</span>
					{/if}
				</label>

				{#if selectedFileName}
					<button
						type="button"
						class="clear-btn"
						aria-label={t(data.locale, 'cancel')}
						disabled={operationInProgress}
						onclick={resetSelection}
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
							<path d="M18 6 6 18" />
							<path d="m6 6 12 12" />
						</svg>
					</button>
				{/if}
			</div>
		</div>

		<div class="actions-row">
			<button
				type="button"
				class="btn btn-outlined"
				class:is-ready={canImportWatchlist}
				disabled={!canImportWatchlist}
				onclick={() => startImport('watchlist')}
			>
				{t(data.locale, 'imdbImportWatchlist')}
			</button>

			<button
				type="button"
				class="btn btn-outlined"
				class:is-ready={canImportRateslist}
				disabled={!canImportRateslist}
				onclick={() => startImport('rates')}
			>
				{t(data.locale, 'imdbImportRateslist')}
			</button>

			{#if operationInProgress}
				<button type="button" class="btn btn-outlined is-cancel" onclick={cancelImport}>
					{t(data.locale, 'cancel')}
				</button>
			{/if}
		</div>
	</div>

	<div class="summary-section">
		<div class="info-line">
			<span>{totalCount} {t(data.locale, 'titles')}</span>
			<span>{successCount} {t(data.locale, 'titles')}</span>
		</div>

		{#if totalCount > 0 && (operationInProgress || processedCount > 0)}
			<label for={progressId} class="visually-hidden">
				{processedCount} / {totalCount} {t(data.locale, 'titles')}
			</label>
			<progress
				id={progressId}
				class="import-progress"
				value={processedCount}
				max={totalCount}
			></progress>
		{/if}

		<p class="visually-hidden" role="status" aria-live="polite">{statusAnnouncement}</p>
	</div>

	{#if rows.length > 0}
		<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
		<div
			class="table-wrapper"
			tabindex="0"
			role="region"
			aria-labelledby={tableCaptionId}
		>
			<table
				class="results-table"
				class:has-rating={isRateList}
				style:--label-status={`"${t(data.locale, 'status')}"`}
				style:--label-id={`"IMDb"`}
				style:--label-title={`"${t(data.locale, 'titles')}"`}
				style:--label-rating={`"${t(data.locale, 'your_rate')}"`}
			>
				<caption id={tableCaptionId} class="visually-hidden">
					{t(data.locale, 'imdbImport')}
				</caption>
				<thead>
					<tr>
						<th scope="col" class="col-status">{t(data.locale, 'status')}</th>
						<th scope="col" class="col-id">IMDb</th>
						<th scope="col" class="col-title">{t(data.locale, 'titles')}</th>
						{#if isRateList}
							<th scope="col" class="col-rating">{t(data.locale, 'your_rate')}</th>
						{/if}
					</tr>
				</thead>
				<tbody>
					{#each rows as row, index (`${row.imdbId}-${index}`)}
						{@const rowStatus = activeIndex === index ? 'active' : statuses[index]}
						<tr class="result-row" class:is-active={rowStatus === 'active'}>
							<td class="col-status">
								{#if rowStatus === 'active'}
									<span class="status-icon is-active" aria-label="In progress">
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
											<path d="M5 22h14" />
											<path d="M5 2h14" />
											<path d="M17 22v-4.172a2 2 0 0 0-.586-1.414L12 12l-4.414 4.414A2 2 0 0 0 7 17.828V22" />
											<path d="M7 2v4.172a2 2 0 0 0 .586 1.414L12 12l4.414-4.414A2 2 0 0 0 17 6.172V2" />
										</svg>
									</span>
								{:else if rowStatus === 'success'}
									<span class="status-icon is-success" aria-label="Imported">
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
											<rect width="18" height="18" x="3" y="3" rx="2" />
											<path d="m9 12 2 2 4-4" />
										</svg>
									</span>
								{:else if rowStatus === 'failed'}
									<span class="status-icon is-failed" aria-label="Failed">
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
											<circle cx="12" cy="12" r="10" />
											<path d="m15 9-6 6" />
											<path d="m9 9 6 6" />
										</svg>
									</span>
								{:else}
									<span class="status-icon is-pending" aria-label="Pending">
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
											<rect width="18" height="18" x="3" y="3" rx="2" />
										</svg>
									</span>
								{/if}
							</td>
							<th scope="row" class="col-id">{row.imdbId}</th>
							<td class="col-title" title={row.title}>{row.title}</td>
							{#if isRateList}
								<td class="col-rating">{row.rating ?? ''}</td>
							{/if}
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
</section>

<style>
	.import-page {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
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

	.import-panel {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
		padding: var(--space-lg);
		border-radius: var(--radius-lg);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 45%, var(--color-bg));
		border: 1px solid var(--color-outline-subtle);
	}

	.picker-row {
		display: flex;
		align-items: stretch;
		gap: var(--space-sm);
	}

	.file-dropzone {
		flex: 1 1 auto;
		min-inline-size: 0;
		min-block-size: 44px;
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		padding-inline: var(--space-md) var(--space-xs);
		border-radius: var(--radius-sm);
		border: 1px dashed var(--color-outline);
		background-color: var(--color-surface);
		transition:
			border-color 150ms ease,
			background-color 150ms ease;
	}

	.file-dropzone:hover:not(.is-disabled),
	.file-dropzone.is-dragging {
		border-color: var(--color-primary);
		background-color: color-mix(in srgb, var(--color-primary) 10%, var(--color-surface));
	}

	.file-dropzone.is-disabled {
		opacity: 0.65;
	}

	.dropzone-label {
		flex: 1 1 auto;
		min-inline-size: 0;
		display: flex;
		align-items: center;
		min-block-size: 42px;
		cursor: pointer;
	}

	.file-dropzone.is-disabled .dropzone-label {
		cursor: default;
	}

	.file-name {
		color: var(--color-text);
		font-size: var(--text-body-md);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.file-placeholder {
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.clear-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 32px;
		block-size: 32px;
		border: none;
		border-radius: var(--radius-full);
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		flex-shrink: 0;
	}

	.clear-btn:hover:not(:disabled) {
		color: var(--color-text);
		background-color: var(--color-surface-elevated);
	}

	.clear-btn:disabled {
		opacity: 0.4;
		cursor: not-allowed;
	}

	.actions-row {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--space-sm);
	}

	.btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-block-size: 40px;
		padding-inline: var(--space-lg);
		border-radius: var(--radius-sm);
		font-size: var(--text-body-md);
		font-weight: 600;
		cursor: pointer;
		transition:
			background-color 150ms ease,
			border-color 150ms ease,
			color 150ms ease;
	}

	.btn-outlined {
		border: 1px solid var(--color-outline);
		background-color: transparent;
		color: var(--color-text);
	}

	.btn-outlined:hover:not(:disabled) {
		background-color: var(--color-surface-elevated);
		border-color: var(--color-text-muted);
	}

	.btn-outlined.is-ready {
		border-color: var(--color-primary);
		color: var(--color-primary);
	}

	.btn-outlined.is-ready:hover:not(:disabled) {
		background-color: color-mix(in srgb, var(--color-primary) 14%, transparent);
	}

	.btn-outlined.is-cancel {
		border-color: var(--color-error);
		color: var(--color-error);
	}

	.btn-outlined.is-cancel:hover:not(:disabled) {
		background-color: color-mix(in srgb, var(--color-error) 12%, transparent);
	}

	.btn:disabled {
		opacity: 0.45;
		cursor: not-allowed;
	}

	.summary-section {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
		padding-block: var(--space-sm);
		border-block: 1px solid var(--color-border);
	}

	.info-line {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		padding-inline: var(--space-xs);
		font-size: var(--text-body-md);
		color: var(--color-text);
	}

	progress.import-progress {
		appearance: none;
		border: 0 solid;
		overflow: clip;
		container-type: inline-size;
		inline-size: 100%;
		block-size: 6px;
		border-radius: var(--radius-full);
		background: var(--color-surface-elevated);
	}

	progress.import-progress::-webkit-progress-bar {
		background: transparent;
	}

	progress.import-progress::-webkit-progress-value {
		background: var(--color-primary);
		border-radius: var(--radius-full);
		transition: inline-size 0.3s ease;
	}

	progress.import-progress::-moz-progress-bar {
		background: var(--color-primary);
		border-radius: var(--radius-full);
		transition: inline-size 0.3s ease;
	}

	.table-wrapper {
		overflow: auto;
		max-inline-size: 100%;
		max-block-size: min(560px, 65dvh);
		container-type: inline-size;
		border: 1px solid var(--color-border);
		border-radius: var(--radius-sm);
		background-color: var(--color-surface);
	}

	.results-table {
		inline-size: 100%;
		border-collapse: separate;
		border-spacing: 0;
		font-size: var(--text-body-sm);
	}

	.results-table thead {
		position: sticky;
		inset-block-start: 0;
		z-index: 2;
		background-color: var(--color-surface-elevated);
	}

	.results-table th,
	.results-table td {
		padding: var(--space-sm) var(--space-md);
		border-block-end: 1px solid var(--color-border);
		border-inline-end: 1px solid color-mix(in srgb, var(--color-border) 55%, transparent);
		text-align: start;
		vertical-align: middle;
	}

	.results-table tr > :last-child {
		border-inline-end: none;
	}

	.results-table tbody tr:last-child > * {
		border-block-end: none;
	}

	.results-table thead th {
		color: var(--color-text-muted);
		font-weight: 600;
		white-space: nowrap;
	}

	.results-table tbody th.col-id {
		position: sticky;
		inset-inline-start: 0;
		background-color: var(--color-surface);
		font-weight: 500;
		font-variant-numeric: tabular-nums;
		white-space: nowrap;
	}

	.result-row.is-active > *,
	.result-row.is-active > th.col-id {
		background-color: color-mix(in srgb, var(--color-primary) 10%, var(--color-surface));
	}

	.col-status {
		inline-size: 48px;
		text-align: center;
	}

	.col-id {
		inline-size: 112px;
	}

	.col-title {
		max-inline-size: 380px;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--color-text);
	}

	.col-rating {
		inline-size: 64px;
		text-align: end;
		font-variant-numeric: tabular-nums;
		font-weight: 600;
		color: var(--color-gold);
	}

	.status-icon {
		display: inline-flex;
		align-items: center;
		justify-content: center;
	}

	.status-icon.is-pending,
	.status-icon.is-active {
		color: var(--color-text-muted);
	}

	.status-icon.is-success {
		color: var(--color-primary);
	}

	.status-icon.is-failed {
		color: var(--color-error);
	}

	@container (width < 460px) {
		.results-table,
		.results-table thead,
		.results-table tbody,
		.results-table tr,
		.results-table th,
		.results-table td {
			display: block;
		}

		.results-table thead {
			display: none;
		}

		.results-table tbody tr {
			padding: var(--space-sm) var(--space-md);
			border-block-end: 1px solid var(--color-border);
		}

		.results-table tbody tr:last-child {
			border-block-end: none;
		}

		.results-table th,
		.results-table td {
			border: none;
			padding: var(--space-xxs) 0;
			inline-size: auto;
			max-inline-size: none;
			text-align: start;
		}

		.results-table tbody th.col-id {
			position: static;
			background: transparent;
			color: var(--color-text-muted);
		}

		.col-status::before {
			content: var(--label-status) ': ';
			color: var(--color-text-muted);
			font-weight: 600;
		}

		.col-id::before {
			content: var(--label-id) ': ';
			color: var(--color-text-muted);
			font-weight: 600;
		}

		.col-title {
			white-space: normal;
		}

		.col-rating::before {
			content: var(--label-rating) ': ';
			color: var(--color-text-muted);
			font-weight: 600;
		}
	}

	@media (max-width: 600px) {
		.picker-row {
			flex-direction: column;
		}
	}
</style>
