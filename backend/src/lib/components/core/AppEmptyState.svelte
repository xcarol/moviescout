<script lang="ts">
	import { EMPTY_SEARCH_ASSET } from '$lib/constants/urls';

	interface Props {
		title: string;
		message?: string;
		imageSrc?: string;
		actionLabel?: string;
		actionHref?: string;
		onAction?: () => void;
	}

	let {
		title,
		message = '',
		imageSrc = EMPTY_SEARCH_ASSET,
		actionLabel = '',
		actionHref = '',
		onAction
	}: Props = $props();
</script>

<div class="empty-state">
	{#if imageSrc}
		<img src={imageSrc} alt="" height="120" class="empty-illustration" loading="lazy" />
	{/if}

	<p class="empty-title">{title}</p>

	{#if message}
		<p class="empty-message">{message}</p>
	{/if}

	{#if actionLabel && actionHref}
		<a class="empty-action" href={actionHref}>{actionLabel}</a>
	{:else if actionLabel && onAction}
		<button type="button" class="empty-action" onclick={onAction}>
			{actionLabel}
		</button>
	{/if}
</div>

<style>
	.empty-state {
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

	.empty-illustration {
		height: 120px;
		width: auto;
		object-fit: contain;
		margin-block-end: var(--space-sm);
	}

	.empty-title {
		font-size: var(--text-title-md);
		font-weight: 600;
		color: var(--color-text);
	}

	.empty-message {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.empty-action {
		margin-block-start: var(--space-sm);
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-height: 40px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-primary);
		font-weight: 600;
		font-size: var(--text-body-md);
		cursor: pointer;
	}

	.empty-action:hover {
		border-color: var(--color-primary);
	}
</style>
