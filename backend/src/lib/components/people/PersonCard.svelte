<script lang="ts">
	import { TMDB_IMAGE_SIZE } from '$lib/constants/urls';
	import { translateDepartment, translateJob, type SupportedLocale } from '$lib/i18n';
	import type { PersonSummary } from '$lib/types/tmdb';
	import { buildPersonHref } from '$lib/utils/person-link';
	import PosterImage from '../core/PosterImage.svelte';

	interface Props {
		person: PersonSummary;
		locale: SupportedLocale;
		isCrew?: boolean;
		contextTitle?: string;
		lazy?: boolean;
	}

	let { person, locale, isCrew = false, contextTitle = '', lazy = true }: Props = $props();

	const href = $derived(
		buildPersonHref(
			person.id,
			contextTitle
				? {
						title: contextTitle,
						role: person.role,
						department: person.department,
						isCrew
					}
				: undefined
		)
	);

	const roleLines = $derived.by(() => {
		const lines: string[] = [];
		if (!isCrew && person.role) {
			lines.push(person.role);
		} else {
			if (person.role) {
				lines.push(translateJob(person.role, locale));
			}
			if (person.department) {
				lines.push(translateDepartment(person.department, locale));
			}
		}
		return lines;
	});
</script>

<a class="person-card-link" {href}>
	<article class="person-card">
		<div class="card-poster">
			<PosterImage
				path={person.profilePath}
				fallbackType="person"
				alt={person.name}
				size={TMDB_IMAGE_SIZE.w300}
				radius="var(--radius-card)"
				fillHeight={true}
				{lazy}
			/>
		</div>

		<div class="card-body">
			<h3 class="card-name">{person.name}</h3>

			{#if roleLines.length > 0}
				<div class="role-lines">
					{#each roleLines as line, idx (idx)}
						<p class="role-line">{line}</p>
					{/each}
				</div>
			{/if}
		</div>
	</article>
</a>

<style>
	.person-card-link {
		display: block;
		min-inline-size: 0;
	}

	.person-card {
		display: flex;
		align-items: stretch;
		min-block-size: var(--card-height);
		block-size: 100%;
		border-radius: var(--radius-card);
		background-color: var(--color-surface);
		border: 1px solid var(--color-border);
		transition: border-color 150ms ease, background-color 150ms ease;
		overflow: clip;
	}

	.person-card-link:hover .person-card {
		border-color: var(--color-primary);
		background-color: var(--color-surface-secondary);
	}

	.card-poster {
		box-sizing: border-box;
		inline-size: var(--card-poster-width);
		flex-shrink: 0;
		padding-block: var(--space-xxs);
		display: flex;
	}

	.card-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
		padding: var(--space-sm) var(--space-md);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.card-name {
		font-size: var(--text-title-md);
		font-weight: 700;
		line-height: 1.25;
		color: var(--color-text);
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: clip;
	}

	.role-lines {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
	}

	.role-line {
		font-size: var(--text-body-md);
		color: var(--color-text-muted);
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		overflow: clip;
	}

	@media (max-width: 600px) {
		.person-card {
			border: none;
		}
	}
</style>
