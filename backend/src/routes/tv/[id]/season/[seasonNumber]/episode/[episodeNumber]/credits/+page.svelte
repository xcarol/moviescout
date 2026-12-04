<script lang="ts">
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TitleCreditsView from '$lib/components/people/TitleCreditsView.svelte';
	import { t } from '$lib/i18n';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();
	const ep = $derived(data.episode);
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	jsonLd={data.seo.jsonLd}
/>

<TitleCreditsView
	locale={data.locale}
	heading={ep.name}
	breadcrumbs={[
		{ label: ep.seriesName, href: `/tv/${ep.tvId}` },
		{
			label: ep.seasonName || t(data.locale, 'seasonLabel', { count: ep.seasonNumber }),
			href: `/tv/${ep.tvId}/season/${ep.seasonNumber}`
		},
		{
			label: ep.name,
			href: `/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber}`
		}
	]}
	cast={ep.cast}
	crew={ep.crew}
	initialRole={data.initialRole}
	basePath={`/tv/${ep.tvId}/season/${ep.seasonNumber}/episode/${ep.episodeNumber}/credits`}
/>
