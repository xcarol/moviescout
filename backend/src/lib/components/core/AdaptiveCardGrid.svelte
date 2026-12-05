<script lang="ts">
	import type { Snippet } from 'svelte';

	interface Props {
		children: Snippet;
	}

	let { children }: Props = $props();
</script>

<div class="adaptive-card-grid">
	{@render children()}
</div>

<style>
	.adaptive-card-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(min(100%, 350px), 1fr));
		gap: var(--space-sm);
		padding-block: var(--space-sm) var(--space-lg);
	}

	@media (max-width: 600px) {
		.adaptive-card-grid {
			display: flex;
			flex-direction: column;
			gap: 0;
			padding-block: 0 var(--space-lg);
		}

		.adaptive-card-grid > :global(*) {
			border-block-end: 1px solid var(--color-border);
		}
	}
</style>
