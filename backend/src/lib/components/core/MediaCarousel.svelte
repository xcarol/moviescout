<script lang="ts">
	import ImageLightboxModal from './ImageLightboxModal.svelte';
	import PosterImage, { type PosterFallbackType } from './PosterImage.svelte';

	interface Props {
		images: string[];
		fallbackType: PosterFallbackType;
		alt: string;
		aspectRatio?: string;
		size?: 'w500' | 'w780' | 'original';
		firstPriority?: 'high' | 'low' | 'normal';
		label?: string;
		radius?: string;
	}

	let {
		images,
		fallbackType,
		alt,
		aspectRatio = '16 / 9',
		size = 'w780',
		firstPriority = 'high',
		label = 'Gallery',
		radius = 'var(--radius-card)'
	}: Props = $props();

	let trackEl: HTMLDivElement | undefined = $state();

	let currentIndex = $state(0);
	let settledIndex = $state(0);
	let announcement = $state('');
	let hasUserInteracted = $state(false);
	let centerRingPos = 0;
	let pendingRingPos: number | null = $state(null);
	let isCompensating = false;
	let scrollDebounceTimer: ReturnType<typeof setTimeout> | undefined;
	let rafPending = false;
	let lightboxOpen = $state(false);
	let lightboxInitialIndex = $state(0);
	let pointerDownX = 0;
	let pointerDownY = 0;
	let wasSlideDragged = false;

	function openLightbox(index: number) {
		if (count === 0) return;
		lightboxInitialIndex = index;
		lightboxOpen = true;
	}

	const count = $derived(images.length);
	const ringImages = $derived(count === 2 ? [...images, ...images] : images);
	const ringCount = $derived(ringImages.length);

	function getSlideElements(): HTMLElement[] {
		if (!trackEl) return [];
		return Array.from(trackEl.children) as HTMLElement[];
	}

	function computeRingOrder(ringPos: number, activeRingPos: number, total: number): number {
		let offset = (ringPos - activeRingPos + total) % total;
		if (offset > Math.floor(total / 2)) {
			offset -= total;
		}
		return offset;
	}

	function applyRingOrders(slides: HTMLElement[], activeRingPos: number) {
		const total = slides.length;
		for (let i = 0; i < total; i++) {
			slides[i].style.order = String(computeRingOrder(i, activeRingPos, total));
		}
	}

	function getNearestRingPos(): number {
		if (!trackEl) return 0;
		const slides = getSlideElements();
		if (slides.length === 0) return 0;

		const trackCenter = trackEl.scrollLeft + trackEl.clientWidth / 2;
		let bestIdx = 0;
		let bestDistance = Number.POSITIVE_INFINITY;

		slides.forEach((slide, idx) => {
			const slideCenter = slide.offsetLeft + slide.offsetWidth / 2;
			const dist = Math.abs(slideCenter - trackCenter);
			if (dist < bestDistance) {
				bestDistance = dist;
				bestIdx = idx;
			}
		});

		return bestIdx;
	}

	function recenterRing(targetRingPos: number) {
		if (!trackEl || ringCount < 3) return;
		if (targetRingPos === centerRingPos) return;

		const slides = getSlideElements();
		const anchor = slides[targetRingPos];
		if (!anchor) return;

		isCompensating = true;
		const beforeLeft = anchor.offsetLeft;
		const prevSnap = trackEl.style.scrollSnapType;
		const prevBehavior = trackEl.style.scrollBehavior;

		trackEl.style.scrollSnapType = 'none';
		trackEl.style.scrollBehavior = 'auto';

		centerRingPos = targetRingPos;
		applyRingOrders(slides, targetRingPos);

		const afterLeft = anchor.offsetLeft;
		const diff = afterLeft - beforeLeft;
		if (diff !== 0) {
			trackEl.scrollTo({ left: trackEl.scrollLeft + diff, behavior: 'instant' });
		}

		trackEl.style.scrollBehavior = prevBehavior;
		trackEl.style.scrollSnapType = prevSnap;
		isCompensating = false;
	}

	function scrollToRingPos(targetRingPos: number, behavior: ScrollBehavior) {
		if (!trackEl) return;
		const slides = getSlideElements();
		const target = slides[targetRingPos];
		if (!target) return;

		trackEl.scrollTo({ left: target.offsetLeft, behavior });
	}

	function handleSettled() {
		if (!trackEl || isCompensating) return;
		const nearestRingPos = getNearestRingPos();

		if (pendingRingPos !== null && nearestRingPos !== pendingRingPos) {
			return;
		}

		pendingRingPos = null;
		recenterRing(nearestRingPos);

		const logicalIdx = nearestRingPos % count;
		currentIndex = logicalIdx;

		if (hasUserInteracted && logicalIdx !== settledIndex) {
			settledIndex = logicalIdx;
			announcement = `${logicalIdx + 1} / ${count}`;
		} else {
			settledIndex = logicalIdx;
		}
	}

	function handleScroll() {
		if (!trackEl || isCompensating) return;

		if (pendingRingPos === null) {
			const nearestRingPos = getNearestRingPos();
			const logicalIdx = nearestRingPos % count;
			if (logicalIdx !== currentIndex) {
				currentIndex = logicalIdx;
			}
			if (nearestRingPos !== centerRingPos && !rafPending) {
				rafPending = true;
				requestAnimationFrame(() => {
					rafPending = false;
					if (pendingRingPos === null && !isCompensating) {
						const latest = getNearestRingPos();
						if (latest !== centerRingPos) {
							recenterRing(latest);
						}
					}
				});
			}
		}

		if (!('onscrollend' in window)) {
			clearTimeout(scrollDebounceTimer);
			scrollDebounceTimer = setTimeout(handleSettled, 140);
		}
	}

	function step(direction: -1 | 1) {
		if (!trackEl || count < 2) return;
		hasUserInteracted = true;

		const baseRingPos = pendingRingPos ?? getNearestRingPos();
		recenterRing(baseRingPos);

		const nextRingPos = (baseRingPos + direction + ringCount) % ringCount;
		pendingRingPos = nextRingPos;
		currentIndex = nextRingPos % count;
		scrollToRingPos(nextRingPos, getScrollBehavior());
	}

	function jumpToMarker(targetIndex: number) {
		if (!trackEl || targetIndex === currentIndex) return;
		hasUserInteracted = true;

		const baseRingPos = getNearestRingPos();
		pendingRingPos = null;
		recenterRing(baseRingPos);

		let targetRingPos = targetIndex;
		if (count === 2) {
			const altRingPos = targetIndex + 2;
			const orderA = Math.abs(computeRingOrder(targetIndex, centerRingPos, ringCount));
			const orderB = Math.abs(computeRingOrder(altRingPos, centerRingPos, ringCount));
			targetRingPos = orderB < orderA ? altRingPos : targetIndex;
		}

		pendingRingPos = targetRingPos;
		currentIndex = targetIndex;
		scrollToRingPos(targetRingPos, getScrollBehavior());
	}

	function getScrollBehavior(): ScrollBehavior {
		if (typeof window === 'undefined') return 'auto';
		return window.matchMedia('(prefers-reduced-motion: no-preference)').matches
			? 'smooth'
			: 'auto';
	}

	$effect(() => {
		const track = trackEl;
		void images;
		if (!track || count < 2) return;

		const slides = getSlideElements();
		if (slides.length === 0) return;

		isCompensating = true;
		centerRingPos = 0;
		pendingRingPos = null;
		currentIndex = 0;
		settledIndex = 0;

		const prevSnap = track.style.scrollSnapType;
		const prevBehavior = track.style.scrollBehavior;
		track.style.scrollSnapType = 'none';
		track.style.scrollBehavior = 'auto';

		applyRingOrders(slides, 0);
		track.scrollTo({ left: slides[0].offsetLeft, behavior: 'instant' });

		track.style.scrollBehavior = prevBehavior;
		track.style.scrollSnapType = prevSnap;
		isCompensating = false;

		return () => {
			clearTimeout(scrollDebounceTimer);
		};
	});
</script>

{#if count === 0}
	<PosterImage path={null} {fallbackType} {alt} {aspectRatio} {size} {radius} />
{:else if count === 1}
	<button
		type="button"
		class="single-image-trigger"
		aria-label={`${alt} — ${label}`}
		onclick={() => openLightbox(0)}
	>
		<PosterImage
			path={images[0]}
			{fallbackType}
			{alt}
			{aspectRatio}
			{size}
			priority={firstPriority}
			{radius}
		/>
	</button>
{:else}
	<section class="carousel" aria-roledescription="carousel" aria-label={label}>
		<div class="carousel-stage" style:border-radius={radius}>
			<div class="carousel-controls">
				<button
					type="button"
					class="nav-btn"
					aria-label="Previous slide"
					onclick={() => step(-1)}
				>
					<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true">
						<path d="M15 18l-6-6 6-6" />
					</svg>
				</button>
				<button
					type="button"
					class="nav-btn"
					aria-label="Next slide"
					onclick={() => step(1)}
				>
					<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true">
						<path d="M9 18l6-6-6-6" />
					</svg>
				</button>
			</div>

			<div
				bind:this={trackEl}
				class="carousel-track"
				role="group"
				aria-label={label}
				onscroll={handleScroll}
				onscrollend={handleSettled}
			>
				{#each ringImages as imgPath, idx (`${idx}-${imgPath}`)}
					{@const logicalIdx = idx % count}
					{@const isDuplicate = count === 2 && idx >= count}
					<div
						class="carousel-slide"
						role={isDuplicate ? undefined : 'group'}
						aria-roledescription={isDuplicate ? undefined : 'slide'}
						aria-label={isDuplicate ? undefined : `${logicalIdx + 1} / ${count}`}
						aria-hidden={isDuplicate ? 'true' : undefined}
					>
						<button
							type="button"
							class="slide-trigger"
							tabindex={isDuplicate ? -1 : undefined}
							aria-label={isDuplicate ? undefined : `${alt} (${logicalIdx + 1} / ${count})`}
							onpointerdown={(e) => {
								pointerDownX = e.clientX;
								pointerDownY = e.clientY;
								wasSlideDragged = false;
							}}
							onpointermove={(e) => {
								if (Math.hypot(e.clientX - pointerDownX, e.clientY - pointerDownY) > 8) {
									wasSlideDragged = true;
								}
							}}
							onclick={() => {
								if (!wasSlideDragged) {
									openLightbox(logicalIdx);
								}
							}}
						>
							<PosterImage
								path={imgPath}
								{fallbackType}
								alt={isDuplicate ? '' : `${alt} (${logicalIdx + 1})`}
								decorative={isDuplicate}
								{aspectRatio}
								{size}
								priority={idx === 0 ? firstPriority : 'normal'}
								radius="0px"
							/>
						</button>
					</div>
				{/each}
			</div>

			<nav class="carousel-markers" aria-label={label}>
				{#each images as imgPath, idx (`${idx}-${imgPath}`)}
					<button
						type="button"
						class="marker-btn"
						aria-label={`${idx + 1} / ${count}`}
						aria-current={idx === currentIndex ? 'true' : undefined}
						onclick={() => jumpToMarker(idx)}
					>
						<span class="marker-dot"></span>
					</button>
				{/each}
			</nav>
		</div>

		<p class="visually-hidden" role="status" aria-live="polite">{announcement}</p>
	</section>
{/if}

{#if count > 0}
	<ImageLightboxModal
		{images}
		initialIndex={lightboxInitialIndex}
		{alt}
		open={lightboxOpen}
		onClose={() => (lightboxOpen = false)}
	/>
{/if}

<style>
	.carousel {
		display: flex;
		flex-direction: column;
		gap: var(--space-sm);
	}

	.carousel-stage {
		position: relative;
		overflow: hidden;
		background-color: var(--color-surface-elevated);
	}

	.carousel-controls {
		position: absolute;
		inset-inline: var(--space-sm);
		inset-block-start: 50%;
		transform: translateY(-50%);
		z-index: 2;
		display: flex;
		justify-content: space-between;
		pointer-events: none;
		opacity: 0;
		transition: opacity 150ms ease;
	}

	@media (hover: hover) {
		.carousel-stage:hover .carousel-controls {
			opacity: 1;
		}

		.carousel-stage:hover .nav-btn {
			pointer-events: auto;
		}
	}

	.carousel-controls:focus-within {
		opacity: 1;
	}

	.carousel-controls:focus-within .nav-btn {
		pointer-events: auto;
	}

	.nav-btn {
		pointer-events: none;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 36px;
		height: 36px;
		border-radius: var(--radius-full);
		border: 1px solid rgba(255, 255, 255, 0.2);
		background-color: rgba(18, 18, 18, 0.72);
		color: var(--color-text);
		touch-action: manipulation;
		cursor: pointer;
	}

	.nav-btn:hover {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		border-color: var(--color-primary);
	}

	.carousel-track {
		display: flex;
		overflow-x: auto;
		scroll-snap-type: x mandatory;
		overscroll-behavior-x: contain;
		scrollbar-width: none;
		touch-action: manipulation;
	}

	.carousel-track::-webkit-scrollbar {
		display: none;
	}

	@media (prefers-reduced-motion: no-preference) {
		.carousel-track {
			scroll-behavior: smooth;
		}
	}

	.carousel-slide {
		flex: 0 0 100%;
		scroll-snap-align: center;
	}

	.single-image-trigger,
	.slide-trigger {
		display: block;
		width: 100%;
		padding: 0;
		margin: 0;
		border: none;
		background: transparent;
		cursor: zoom-in;
		text-align: inherit;
	}

	.carousel-markers {
		position: absolute;
		inset-block-end: var(--space-xl);
		inset-inline: var(--space-sm);
		z-index: 2;
		display: flex;
		justify-content: center;
		align-items: center;
		flex-wrap: nowrap;
		gap: var(--space-xxs);
		pointer-events: none;
	}

	.marker-btn {
		pointer-events: auto;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		flex: 0 1 20px;
		min-width: 0;
		height: 24px;
		padding-inline: var(--space-xxs);
		border: none;
		background: transparent;
		cursor: pointer;
		touch-action: manipulation;
	}

	.marker-btn[aria-current='true'] {
		flex: 0 1 28px;
	}

	.marker-dot {
		display: block;
		width: 100%;
		max-width: 8px;
		height: 8px;
		border-radius: var(--radius-full);
		background-color: rgba(245, 245, 245, 0.55);
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.6);
		transition: max-width 150ms ease, background-color 150ms ease;
	}

	.marker-btn[aria-current='true'] .marker-dot {
		max-width: 16px;
		background-color: var(--color-primary);
		outline: 1px solid var(--color-text);
	}
</style>
