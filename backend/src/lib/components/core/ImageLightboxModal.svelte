<script lang="ts">
	import { tmdbImageUrl } from '$lib/constants/urls';

	interface Props {
		images: string[];
		alt: string;
	}

	const MIN_SCALE = 1;
	const MAX_SCALE = 4;
	const DOUBLE_TAP_SCALE = 2.5;
	const ZOOM_THRESHOLD = 1.01;

	let { images, alt }: Props = $props();

	let dialogEl: HTMLDialogElement | undefined = $state();
	let trackEl: HTMLDivElement | undefined = $state();

	let isOpen = $state(false);
	let activeIndex = $state(0);
	let scale = $state(1);
	let tx = $state(0);
	let ty = $state(0);
	let isDragging = $state(false);
	let failedIndices = $state<Record<number, boolean>>({});

	let centerRingPos = $state(0);
	let pendingRingPos: number | null = $state(null);
	let isCompensating = false;
	let weEnteredFullscreen = false;
	let scrollDebounceTimer: ReturnType<typeof setTimeout> | undefined;
	let rafPending = false;

	const activePointers = new Map<number, { x: number; y: number }>();
	let pinchStartDist = 0;
	let pinchStartScale = 1;
	let dragStartX = 0;
	let dragStartY = 0;
	let dragStartTx = 0;
	let dragStartTy = 0;
	let lastTapTime = 0;
	let lastTapX = 0;
	let lastTapY = 0;

	const count = $derived(images.length);
	const ringImages = $derived(count === 2 ? [...images, ...images] : images);
	const ringCount = $derived(ringImages.length);
	const isZoomed = $derived(scale > ZOOM_THRESHOLD);

	export function openAt(index = 0) {
		if (!dialogEl || images.length === 0) return;

		const startIdx = Math.max(0, Math.min(images.length - 1, index));
		isOpen = true;
		activeIndex = startIdx;
		failedIndices = {};
		resetZoom();

		if (!dialogEl.open) {
			dialogEl.showModal();
		}

		// Request fullscreen on the document root synchronously inside the click handler;
		// calling requestFullscreen() directly on a modal <dialog> is rejected by browsers
		// because showModal() already places the dialog in the top layer.
		if (document.fullscreenEnabled && !document.fullscreenElement) {
			weEnteredFullscreen = true;
			void document.documentElement.requestFullscreen().catch(() => {
				weEnteredFullscreen = false;
			});
		}

		if (trackEl && count >= 2) {
			const slides = getSlideElements();
			if (slides.length > 0) {
				isCompensating = true;
				centerRingPos = startIdx;
				pendingRingPos = null;

				const prevSnap = trackEl.style.scrollSnapType;
				const prevBehavior = trackEl.style.scrollBehavior;
				trackEl.style.scrollSnapType = 'none';
				trackEl.style.scrollBehavior = 'auto';

				applyRingOrders(slides, startIdx);
				trackEl.scrollTo({ left: slides[startIdx].offsetLeft, behavior: 'instant' });

				trackEl.style.scrollBehavior = prevBehavior;
				trackEl.style.scrollSnapType = prevSnap;
				isCompensating = false;
			}
		}
	}

	function resolveImageSrc(path: string, logicalIdx: number): string {
		if (!path || failedIndices[logicalIdx]) return '/assets/backdrop-placeholder.png';
		if (path.startsWith('http://') || path.startsWith('https://') || path.startsWith('/assets/')) {
			return path;
		}
		return tmdbImageUrl(path, 'original');
	}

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

	function getScrollBehavior(): ScrollBehavior {
		if (typeof window === 'undefined') return 'auto';
		return window.matchMedia('(prefers-reduced-motion: no-preference)').matches
			? 'smooth'
			: 'auto';
	}

	function resetZoom() {
		scale = 1;
		tx = 0;
		ty = 0;
		isDragging = false;
	}

	function clampTranslation(nextScale: number, nextTx: number, nextTy: number) {
		if (!trackEl || nextScale <= ZOOM_THRESHOLD) {
			return { x: 0, y: 0 };
		}
		const maxX = ((nextScale - 1) * trackEl.clientWidth) / 2;
		const maxY = ((nextScale - 1) * trackEl.clientHeight) / 2;
		return {
			x: Math.max(-maxX, Math.min(maxX, nextTx)),
			y: Math.max(-maxY, Math.min(maxY, nextTy))
		};
	}

	function setZoomAroundPoint(nextScale: number, clientX: number, clientY: number) {
		const clampedScale = Math.max(MIN_SCALE, Math.min(MAX_SCALE, nextScale));
		if (clampedScale <= ZOOM_THRESHOLD) {
			resetZoom();
			return;
		}

		if (!trackEl) {
			scale = clampedScale;
			return;
		}

		const rect = trackEl.getBoundingClientRect();
		const offsetX = clientX - (rect.left + rect.width / 2);
		const offsetY = clientY - (rect.top + rect.height / 2);
		const ratio = clampedScale / scale;

		const nextTx = offsetX - (offsetX - tx) * ratio;
		const nextTy = offsetY - (offsetY - ty) * ratio;
		const clamped = clampTranslation(clampedScale, nextTx, nextTy);

		scale = clampedScale;
		tx = clamped.x;
		ty = clamped.y;
	}

	function toggleDoubleTapZoom(clientX: number, clientY: number) {
		if (isZoomed) {
			resetZoom();
		} else {
			setZoomAroundPoint(DOUBLE_TAP_SCALE, clientX, clientY);
		}
	}

	function handleSettled() {
		if (!trackEl || isCompensating || isZoomed) return;
		const nearestRingPos = getNearestRingPos();

		if (pendingRingPos !== null && nearestRingPos !== pendingRingPos) {
			return;
		}

		pendingRingPos = null;
		recenterRing(nearestRingPos);
		activeIndex = nearestRingPos % count;
	}

	function handleScroll() {
		if (!trackEl || isCompensating || isZoomed) return;

		if (pendingRingPos === null) {
			const nearestRingPos = getNearestRingPos();
			const logicalIdx = nearestRingPos % count;
			if (logicalIdx !== activeIndex) {
				activeIndex = logicalIdx;
			}
			if (nearestRingPos !== centerRingPos && !rafPending) {
				rafPending = true;
				requestAnimationFrame(() => {
					rafPending = false;
					if (pendingRingPos === null && !isCompensating && !isZoomed) {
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
		if (!trackEl || count < 2 || isZoomed) return;

		const baseRingPos = pendingRingPos ?? getNearestRingPos();
		recenterRing(baseRingPos);

		const nextRingPos = (baseRingPos + direction + ringCount) % ringCount;
		pendingRingPos = nextRingPos;
		activeIndex = nextRingPos % count;
		scrollToRingPos(nextRingPos, getScrollBehavior());
	}

	function jumpToDot(targetIndex: number) {
		if (!trackEl || targetIndex === activeIndex || isZoomed) return;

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
		activeIndex = targetIndex;
		scrollToRingPos(targetRingPos, getScrollBehavior());
	}

	function handleWheel(e: WheelEvent) {
		if (!isOpen) return;
		if (e.ctrlKey) {
			e.preventDefault();
			setZoomAroundPoint(scale * (1 - e.deltaY * 0.01), e.clientX, e.clientY);
			return;
		}
		if (isZoomed || Math.abs(e.deltaY) >= Math.abs(e.deltaX)) {
			if (Math.abs(e.deltaY) < 0.5) return;
			e.preventDefault();
			const factor = e.deltaY < 0 ? 1.15 : 1 / 1.15;
			setZoomAroundPoint(scale * factor, e.clientX, e.clientY);
		}
	}

	function handlePointerDown(e: PointerEvent) {
		if (e.button !== 0 && e.pointerType === 'mouse') return;
		activePointers.set(e.pointerId, { x: e.clientX, y: e.clientY });

		if (activePointers.size === 2) {
			trackEl?.setPointerCapture(e.pointerId);
			const [p1, p2] = Array.from(activePointers.values());
			pinchStartDist = Math.hypot(p2.x - p1.x, p2.y - p1.y);
			pinchStartScale = scale;
			isDragging = false;
			return;
		}

		if (activePointers.size === 1 && isZoomed) {
			trackEl?.setPointerCapture(e.pointerId);
			isDragging = true;
			dragStartX = e.clientX;
			dragStartY = e.clientY;
			dragStartTx = tx;
			dragStartTy = ty;
		}
	}

	function handlePointerMove(e: PointerEvent) {
		if (!activePointers.has(e.pointerId)) return;
		activePointers.set(e.pointerId, { x: e.clientX, y: e.clientY });

		if (activePointers.size === 2 && pinchStartDist > 0) {
			const [p1, p2] = Array.from(activePointers.values());
			const dist = Math.hypot(p2.x - p1.x, p2.y - p1.y);
			const midX = (p1.x + p2.x) / 2;
			const midY = (p1.y + p2.y) / 2;
			setZoomAroundPoint(pinchStartScale * (dist / pinchStartDist), midX, midY);
			return;
		}

		if (activePointers.size === 1 && isDragging && isZoomed) {
			const clamped = clampTranslation(
				scale,
				dragStartTx + (e.clientX - dragStartX),
				dragStartTy + (e.clientY - dragStartY)
			);
			tx = clamped.x;
			ty = clamped.y;
		}
	}

	function handlePointerUp(e: PointerEvent) {
		const hadSinglePointer = activePointers.size === 1;
		activePointers.delete(e.pointerId);
		if (trackEl?.hasPointerCapture(e.pointerId)) {
			trackEl.releasePointerCapture(e.pointerId);
		}

		if (activePointers.size < 2) {
			pinchStartDist = 0;
		}
		if (activePointers.size === 0) {
			isDragging = false;
			if (hadSinglePointer && e.pointerType !== 'mouse') {
				const now = Date.now();
				if (
					now - lastTapTime < 280 &&
					Math.hypot(e.clientX - lastTapX, e.clientY - lastTapY) < 32
				) {
					toggleDoubleTapZoom(e.clientX, e.clientY);
					lastTapTime = 0;
				} else {
					lastTapTime = now;
					lastTapX = e.clientX;
					lastTapY = e.clientY;
				}
			}
		}
	}

	function handleKeyDown(e: KeyboardEvent) {
		if (!isOpen) return;
		if (e.key === 'ArrowLeft' && !isZoomed && count > 1) {
			e.preventDefault();
			step(-1);
		} else if (e.key === 'ArrowRight' && !isZoomed && count > 1) {
			e.preventDefault();
			step(1);
		} else if (e.key === '+' || e.key === '=') {
			e.preventDefault();
			const rect = trackEl?.getBoundingClientRect();
			if (rect) {
				setZoomAroundPoint(scale * 1.4, rect.left + rect.width / 2, rect.top + rect.height / 2);
			}
		} else if (e.key === '-') {
			e.preventDefault();
			const rect = trackEl?.getBoundingClientRect();
			if (rect) {
				setZoomAroundPoint(scale / 1.4, rect.left + rect.width / 2, rect.top + rect.height / 2);
			}
		} else if (e.key === '0') {
			e.preventDefault();
			resetZoom();
		}
	}

	function alignTrackToCenter() {
		if (!trackEl || count < 2) return;
		const slides = getSlideElements();
		const target = slides[centerRingPos];
		if (!target) return;

		isCompensating = true;
		const prevSnap = trackEl.style.scrollSnapType;
		const prevBehavior = trackEl.style.scrollBehavior;
		trackEl.style.scrollSnapType = 'none';
		trackEl.style.scrollBehavior = 'auto';
		trackEl.scrollTo({ left: target.offsetLeft, behavior: 'instant' });
		trackEl.style.scrollBehavior = prevBehavior;
		trackEl.style.scrollSnapType = prevSnap;
		isCompensating = false;
	}

	function handleFullscreenChange() {
		if (!dialogEl) return;
		if (document.fullscreenElement && isOpen) {
			requestAnimationFrame(alignTrackToCenter);
			return;
		}
		if (!document.fullscreenElement && weEnteredFullscreen && dialogEl.open) {
			weEnteredFullscreen = false;
			dialogEl.close();
		}
	}

	function handleDialogClose() {
		isOpen = false;
		clearTimeout(scrollDebounceTimer);
		if (weEnteredFullscreen && document.fullscreenElement) {
			weEnteredFullscreen = false;
			void document.exitFullscreen().catch(() => {});
		} else {
			weEnteredFullscreen = false;
		}
	}
</script>

<svelte:window onkeydown={handleKeyDown} onfullscreenchange={handleFullscreenChange} />

<dialog
	bind:this={dialogEl}
	class="lightbox-dialog"
	aria-label={alt}
	onclose={handleDialogClose}
>
	<div class="lightbox-topbar">
		<div class="lightbox-counter">
			{#if count > 1 && !isZoomed}
				<span>{activeIndex + 1} / {count}</span>
			{/if}
		</div>

		<div class="lightbox-actions">
			<button
				type="button"
				class="bar-btn"
				aria-label="Zoom out"
				disabled={scale <= MIN_SCALE}
				onclick={() => {
					const rect = trackEl?.getBoundingClientRect();
					if (rect) {
						setZoomAroundPoint(scale / 1.4, rect.left + rect.width / 2, rect.top + rect.height / 2);
					}
				}}
			>
				<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
					<circle cx="11" cy="11" r="8" />
					<path d="m21 21-4.3-4.3M8 11h6" />
				</svg>
			</button>

			{#if isZoomed}
				<button
					type="button"
					class="bar-btn zoom-pct"
					aria-label="Reset zoom"
					onclick={resetZoom}
				>
					{Math.round(scale * 100)}%
				</button>
			{/if}

			<button
				type="button"
				class="bar-btn"
				aria-label="Zoom in"
				disabled={scale >= MAX_SCALE}
				onclick={() => {
					const rect = trackEl?.getBoundingClientRect();
					if (rect) {
						setZoomAroundPoint(scale * 1.4, rect.left + rect.width / 2, rect.top + rect.height / 2);
					}
				}}
			>
				<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
					<circle cx="11" cy="11" r="8" />
					<path d="m21 21-4.3-4.3M11 8v6M8 11h6" />
				</svg>
			</button>

			<button
				type="button"
				class="bar-btn"
				aria-label="Close"
				onclick={() => dialogEl?.close()}
			>
				<svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
					<path d="M18 6 6 18M6 6l12 12" />
				</svg>
			</button>
		</div>
	</div>

	<div
		bind:this={trackEl}
		class="lightbox-track"
		class:is-zoomed={isZoomed}
		class:is-dragging={isDragging}
		role="region"
		aria-label={alt}
		onscroll={handleScroll}
		onscrollend={handleSettled}
		onwheel={handleWheel}
		ondblclick={(e) => toggleDoubleTapZoom(e.clientX, e.clientY)}
		onpointerdown={handlePointerDown}
		onpointermove={handlePointerMove}
		onpointerup={handlePointerUp}
		onpointercancel={handlePointerUp}
	>
		{#each ringImages as imgPath, idx (`${idx}-${imgPath}`)}
			{@const logicalIdx = idx % count}
			{@const isDuplicate = count === 2 && idx >= count}
			{@const isCurrentSlide = count < 2 ? idx === 0 : idx === centerRingPos}
			<div class="lightbox-slide" aria-hidden={isDuplicate ? 'true' : undefined}>
				{#if isOpen}
					<img
						src={resolveImageSrc(imgPath, logicalIdx)}
						alt={isDuplicate ? '' : count > 1 ? `${alt} (${logicalIdx + 1})` : alt}
						class="lightbox-image"
						class:is-dragging={isDragging}
						style:transform={isCurrentSlide
							? `translate3d(${tx}px, ${ty}px, 0) scale(${scale})`
							: undefined}
						draggable="false"
						onerror={() => {
							failedIndices = { ...failedIndices, [logicalIdx]: true };
						}}
					/>
				{/if}
			</div>
		{/each}
	</div>

	{#if count > 1 && !isZoomed}
		<button
			type="button"
			class="nav-btn nav-prev"
			aria-label="Previous image"
			onclick={() => step(-1)}
		>
			<svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true">
				<path d="M15 18l-6-6 6-6" />
			</svg>
		</button>

		<button
			type="button"
			class="nav-btn nav-next"
			aria-label="Next image"
			onclick={() => step(1)}
		>
			<svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true">
				<path d="M9 18l6-6-6-6" />
			</svg>
		</button>

		<nav class="lightbox-dots" aria-label={alt}>
			{#each images as imgPath, idx (`${idx}-${imgPath}`)}
				<button
					type="button"
					class="dot-btn"
					aria-label={`${idx + 1} / ${count}`}
					aria-current={idx === activeIndex ? 'true' : undefined}
					onclick={() => jumpToDot(idx)}
				>
					<span class="dot"></span>
				</button>
			{/each}
		</nav>
	{/if}
</dialog>

<style>
	.lightbox-dialog {
		position: fixed;
		inset: 0;
		width: 100vw;
		height: 100dvh;
		max-width: 100vw;
		max-height: 100dvh;
		margin: 0;
		padding: 0;
		border: none;
		background-color: var(--color-bg);
		color: var(--color-text);
		overflow: hidden;
	}

	.lightbox-dialog::backdrop {
		background-color: var(--color-bg);
	}

	.lightbox-topbar {
		position: absolute;
		inset-block-start: 0;
		inset-inline: 0;
		z-index: 4;
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: var(--space-md) var(--space-lg);
		pointer-events: none;
		background: linear-gradient(to bottom, rgba(18, 18, 18, 0.72), transparent);
	}

	.lightbox-counter {
		font-size: var(--text-body-md);
		font-weight: 600;
		font-variant-numeric: tabular-nums;
		color: var(--color-text);
	}

	.lightbox-actions {
		display: flex;
		align-items: center;
		gap: var(--space-xs);
		pointer-events: auto;
	}

	.bar-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 38px;
		height: 38px;
		padding-inline: var(--space-xs);
		border-radius: var(--radius-full);
		border: 1px solid rgba(255, 255, 255, 0.16);
		background-color: rgba(18, 18, 18, 0.72);
		color: var(--color-text);
		cursor: pointer;
	}

	.bar-btn:hover:not(:disabled) {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		border-color: var(--color-primary);
	}

	.bar-btn:disabled {
		opacity: 0.35;
		cursor: default;
	}

	.zoom-pct {
		padding-inline: var(--space-sm);
		font-size: var(--text-body-sm);
		font-weight: 700;
		font-variant-numeric: tabular-nums;
	}

	.lightbox-track {
		width: 100%;
		height: 100%;
		display: flex;
		overflow-x: auto;
		scroll-snap-type: x mandatory;
		overscroll-behavior-x: contain;
		scrollbar-width: none;
		touch-action: pan-x;
		user-select: none;
		cursor: zoom-in;
	}

	.lightbox-track::-webkit-scrollbar {
		display: none;
	}

	@media (prefers-reduced-motion: no-preference) {
		.lightbox-track {
			scroll-behavior: smooth;
		}
	}

	.lightbox-track.is-zoomed {
		overflow-x: hidden;
		scroll-snap-type: none;
		touch-action: none;
		cursor: grab;
	}

	.lightbox-track.is-dragging {
		cursor: grabbing;
	}

	.lightbox-slide {
		flex: 0 0 100%;
		width: 100%;
		height: 100%;
		scroll-snap-align: center;
		display: flex;
		align-items: center;
		justify-content: center;
		overflow: hidden;
	}

	.lightbox-image {
		max-width: 100%;
		max-height: 100%;
		object-fit: contain;
		transform-origin: center center;
		transition: transform 180ms cubic-bezier(0.22, 1, 0.36, 1);
		will-change: transform;
	}

	.lightbox-image.is-dragging {
		transition: none;
	}

	.nav-btn {
		position: absolute;
		inset-block-start: 50%;
		transform: translateY(-50%);
		z-index: 4;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 44px;
		height: 44px;
		border-radius: var(--radius-full);
		border: 1px solid rgba(255, 255, 255, 0.2);
		background-color: rgba(18, 18, 18, 0.72);
		color: var(--color-text);
		cursor: pointer;
	}

	.nav-btn:hover {
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		border-color: var(--color-primary);
	}

	.nav-prev {
		inset-inline-start: var(--space-md);
	}

	.nav-next {
		inset-inline-end: var(--space-md);
	}

	.lightbox-dots {
		position: absolute;
		inset-block-end: var(--space-lg);
		inset-inline: var(--space-md);
		z-index: 4;
		display: flex;
		justify-content: center;
		align-items: center;
		gap: var(--space-xxs);
		pointer-events: none;
	}

	.dot-btn {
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
	}

	.dot-btn[aria-current='true'] {
		flex: 0 1 28px;
	}

	.dot {
		display: block;
		width: 100%;
		max-width: 8px;
		height: 8px;
		border-radius: var(--radius-full);
		background-color: rgba(245, 245, 245, 0.55);
		transition: max-width 150ms ease, background-color 150ms ease;
	}

	.dot-btn[aria-current='true'] .dot {
		max-width: 16px;
		background-color: var(--color-primary);
	}
</style>
