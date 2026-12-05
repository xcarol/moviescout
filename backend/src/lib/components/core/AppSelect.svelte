<script lang="ts" module>
	export interface SelectOption {
		value: string;
		label: string;
	}
</script>

<script lang="ts">
	interface Props {
		id?: string;
		name?: string;
		value: string;
		options: SelectOption[];
		onChange: (value: string) => void;
		ariaLabel?: string;
		disabled?: boolean;
		variant?: 'flat' | 'control' | 'outlined';
		active?: boolean;
		expanded?: boolean;
		arrowDirection?: 'down' | 'up';
	}

	let {
		id,
		name,
		value,
		options,
		onChange,
		ariaLabel,
		disabled = false,
		variant = 'flat',
		active = false,
		expanded = false,
		arrowDirection = 'down'
	}: Props = $props();
</script>

<span
	class="ms-select-wrap variant-{variant}"
	class:is-expanded={expanded}
	class:is-active={active}
	class:is-disabled={disabled}
>
	<select
		{id}
		{name}
		aria-label={ariaLabel}
		class="ms-select variant-{variant}"
		class:is-expanded={expanded}
		class:is-active={active}
		class:is-arrow-up={arrowDirection === 'up'}
		{value}
		{disabled}
		onchange={(e) => onChange(e.currentTarget.value)}
	>
		{#each options as opt (opt.value)}
			<option value={opt.value}>{opt.label}</option>
		{/each}
	</select>
	<svg
		class="ms-select-arrow"
		viewBox="0 0 24 24"
		width="20"
		height="20"
		fill="currentColor"
		aria-hidden="true"
	>
		{#if arrowDirection === 'up'}
			<path d="m7 14 5-5 5 5z" />
		{:else}
			<path d="m7 10 5 5 5-5z" />
		{/if}
	</svg>
</span>
