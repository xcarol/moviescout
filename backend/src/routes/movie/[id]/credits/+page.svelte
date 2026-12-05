<script lang="ts">
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import TitleCreditsView from '$lib/components/people/TitleCreditsView.svelte';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();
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
	heading={data.details.title}
	breadcrumbs={[{ label: data.details.title, href: `/movie/${data.details.id}` }]}
	cast={data.details.cast}
	crew={data.details.crew}
	initialRole={data.initialRole}
	basePath={`/movie/${data.details.id}/credits`}
/>
