<script lang="ts">
	import { ERROR_NETWORK_ASSET } from '$lib/constants/urls';

	interface Props {
		title: string;
		message?: string;
		retryLabel: string;
		onRetry: () => void;
	}

	let { title, message = '', retryLabel, onRetry }: Props = $props();
</script>

<div class="error-box" role="alert">
	<img src={ERROR_NETWORK_ASSET} alt="" height="120" class="error-illustration" loading="lazy" />
	<p class="error-title">{title}</p>
	{#if message}
		<p class="error-msg">{message}</p>
	{/if}
	<button type="button" class="retry-btn" onclick={onRetry}>
		{retryLabel}
	</button>
</div>

<style>
	.error-box {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		text-align: center;
		gap: var(--space-sm);
		padding: var(--space-xxl) var(--space-xl);
		margin-inline: auto;
		max-width: 460px;
	}

	.error-illustration {
		height: 120px;
		width: auto;
		object-fit: contain;
		margin-block-end: var(--space-sm);
	}

	.error-title {
		font-size: var(--text-title-md);
		font-weight: 600;
		color: var(--color-text);
	}

	.error-msg {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.retry-btn {
		margin-block-start: var(--space-sm);
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-height: 40px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-weight: 700;
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	.retry-btn:hover {
		border-color: var(--color-primary);
	}
</style>
