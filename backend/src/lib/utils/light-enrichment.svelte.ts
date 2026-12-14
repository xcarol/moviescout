import { browser } from '$app/environment';
import type { MediaType, TitleLightMeta } from '$lib/types/tmdb';

const BATCH_SIZE = 20;
const FLUSH_CONCURRENCY = 2;

let metaByKey = $state<Record<string, TitleLightMeta>>({});
let settledKeys = $state<Record<string, true>>({});
let contextSignature = '';
const requested = new Set<string>();
const queue: Array<{ id: number; mediaType: MediaType; key: string }> = [];
let flushing = $state(false);
let pendingCount = $state(0);

function resetIfContextChanged(locale: string, region: string) {
	const nextSig = `${locale}:${region}`;
	if (contextSignature && contextSignature !== nextSig) {
		metaByKey = {};
		settledKeys = {};
		requested.clear();
		queue.length = 0;
		pendingCount = 0;
	}
	contextSignature = nextSig;
}

async function fetchBatch(
	chunk: Array<{ id: number; mediaType: MediaType; key: string }>
): Promise<Record<string, TitleLightMeta> | null> {
	try {
		const response = await fetch('/api/titles/light', {
			method: 'POST',
			headers: { 'content-type': 'application/json' },
			body: JSON.stringify({
				items: chunk.map(({ id, mediaType }) => ({ id, mediaType }))
			})
		});
		if (!response.ok) return null;
		const data = (await response.json()) as { meta?: Record<string, TitleLightMeta> };
		return data.meta ?? null;
	} catch {
		// Ignore transient enrichment failures; cards remain functional with base SSR data.
		return null;
	}
}

async function flush(expectedSignature: string) {
	if (flushing || !browser) return;
	flushing = true;
	const bufferedMeta: Record<string, TitleLightMeta> = {};
	const processedKeys: string[] = [];
	try {
		while (queue.length > 0 && contextSignature === expectedSignature) {
			const chunks: Array<Array<{ id: number; mediaType: MediaType; key: string }>> = [];
			while (chunks.length < FLUSH_CONCURRENCY && queue.length > 0) {
				const chunk = queue.splice(0, BATCH_SIZE);
				for (const item of chunk) {
					processedKeys.push(item.key);
				}
				chunks.push(chunk);
			}
			pendingCount = queue.length;

			const results = await Promise.all(chunks.map((chunk) => fetchBatch(chunk)));
			if (contextSignature !== expectedSignature) return;

			for (const batchMeta of results) {
				if (batchMeta) {
					Object.assign(bufferedMeta, batchMeta);
				}
			}
		}

		if (contextSignature === expectedSignature) {
			if (Object.keys(bufferedMeta).length > 0) {
				metaByKey = { ...metaByKey, ...bufferedMeta };
			}
			if (processedKeys.length > 0) {
				const nextSettled = { ...settledKeys };
				for (const key of processedKeys) {
					nextSettled[key] = true;
				}
				settledKeys = nextSettled;
			}
		}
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
	pendingCount = queue.length;

	if (queue.length > 0) {
		void flush(contextSignature);
	}
}

function reset(locale: string, region: string) {
	contextSignature = `${locale}:${region}`;
	metaByKey = {};
	settledKeys = {};
	requested.clear();
	queue.length = 0;
	pendingCount = 0;
}

function isSettled(mediaType: MediaType, id: number): boolean {
	const key = `${mediaType}_${id}`;
	return key in metaByKey || key in settledKeys;
}

export function createTitleLightEnricher() {
	return {
		get metaByKey() {
			return metaByKey;
		},
		get isLoading() {
			return flushing || pendingCount > 0;
		},
		isSettled,
		enqueue,
		reset
	};
}
