import { browser } from '$app/environment';
import type { MediaType, TitleLightMeta } from '$lib/types/tmdb';

const BATCH_SIZE = 20;

export function createTitleLightEnricher() {
	let metaByKey = $state<Record<string, TitleLightMeta>>({});
	let contextSignature = '';
	const requested = new Set<string>();
	const queue: Array<{ id: number; mediaType: MediaType; key: string }> = [];
	let flushing = false;

	function resetIfContextChanged(locale: string, region: string) {
		const nextSig = `${locale}:${region}`;
		if (contextSignature && contextSignature !== nextSig) {
			metaByKey = {};
			requested.clear();
			queue.length = 0;
		}
		contextSignature = nextSig;
	}

	async function flush(expectedSignature: string) {
		if (flushing || !browser) return;
		flushing = true;
		try {
			while (queue.length > 0 && contextSignature === expectedSignature) {
				const chunk = queue.splice(0, BATCH_SIZE);
				const response = await fetch('/api/titles/light', {
					method: 'POST',
					headers: { 'content-type': 'application/json' },
					body: JSON.stringify({
						items: chunk.map(({ id, mediaType }) => ({ id, mediaType }))
					})
				});
				if (!response.ok || contextSignature !== expectedSignature) continue;
				const data = (await response.json()) as { meta?: Record<string, TitleLightMeta> };
				if (data.meta && Object.keys(data.meta).length > 0) {
					metaByKey = { ...metaByKey, ...data.meta };
				}
			}
		} catch {
			// Ignore transient enrichment failures; cards remain functional with base SSR data.
		} finally {
			flushing = false;
		}
	}

	function enqueue(
		items: ReadonlyArray<{ id: number; mediaType: MediaType }>,
		locale: string,
		region: string
	) {
		if (!browser) return;
		resetIfContextChanged(locale, region);

		for (const item of items) {
			const key = `${item.mediaType}_${item.id}`;
			if (requested.has(key) || key in metaByKey) continue;
			requested.add(key);
			queue.push({ id: item.id, mediaType: item.mediaType, key });
		}

		if (queue.length > 0) {
			void flush(contextSignature);
		}
	}

	return {
		get metaByKey() {
			return metaByKey;
		},
		enqueue,
		reset(locale: string, region: string) {
			contextSignature = `${locale}:${region}`;
			metaByKey = {};
			requested.clear();
			queue.length = 0;
		}
	};
}
