<script lang="ts">
	import { browser } from '$app/environment';

	interface Props {
		hasMore: boolean;
		loading?: boolean;
		onLoadMore: () => void;
	}

	let { hasMore, loading = false, onLoadMore }: Props = $props();

	let sentinelEl: HTMLDivElement | undefined = $state();

	$effect(() => {
		if (!browser || !sentinelEl || !hasMore || loading) return;

		const observer = new IntersectionObserver(
			(entries) => {
				if (entries.some((entry) => entry.isIntersecting)) {
					onLoadMore();
				}
			},
			{ rootMargin: '400px 0px' }
		);

		observer.observe(sentinelEl);
		return () => observer.disconnect();
	});
</script>

{#if hasMore || loading}
	<div bind:this={sentinelEl} class="scroll-sentinel" aria-hidden="true">
		{#if loading}
			<span class="spinner"></span>
		{/if}
	</div>
{/if}

<style>
	.scroll-sentinel {
		display: flex;
		align-items: center;
		justify-content: center;
		min-height: 48px;
		padding-block: var(--space-md);
		width: 100%;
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

	@media (prefers-reduced-motion: reduce) {
		.spinner {
			animation-duration: 2s;
		}
	}
</style>
