import { browser } from '$app/environment';

export interface SnackBarItem {
	id: number;
	message: string;
	actionLabel?: string;
	onAction?: () => void;
	durationMs: number;
}

let currentSnack = $state<SnackBarItem | null>(null);
let liveAnnouncement = $state('');
let nextId = 1;
let dismissTimer: ReturnType<typeof setTimeout> | null = null;
let paused = false;
let remainingMs = 0;
let timerStartedAt = 0;

function clearTimer() {
	if (dismissTimer) {
		clearTimeout(dismissTimer);
		dismissTimer = null;
	}
}

function scheduleDismiss(ms: number) {
	clearTimer();
	remainingMs = ms;
	timerStartedAt = Date.now();
	dismissTimer = setTimeout(() => {
		currentSnack = null;
		dismissTimer = null;
	}, ms);
}

export function showSnackBar(
	message: string,
	options?: {
		actionLabel?: string;
		onAction?: () => void;
		durationMs?: number;
	}
): void {
	const trimmed = message.trim();
	if (!trimmed) return;

	const hasAction = Boolean(options?.actionLabel && options?.onAction);
	const durationMs = options?.durationMs ?? (hasAction ? 8000 : 4000);
	const id = nextId++;

	paused = false;
	currentSnack = {
		id,
		message: trimmed,
		actionLabel: options?.actionLabel,
		onAction: options?.onAction,
		durationMs
	};

	const announceText = hasAction ? `${trimmed}. Actions available.` : trimmed;
	if (browser) {
		const docWithAriaNotify = document as Document & {
			ariaNotify?: (announcement: string) => void;
		};
		if (typeof docWithAriaNotify.ariaNotify === 'function') {
			docWithAriaNotify.ariaNotify(announceText);
		} else {
			liveAnnouncement = '';
			queueMicrotask(() => {
				liveAnnouncement = announceText;
			});
		}
		scheduleDismiss(durationMs);
	}
}

export function dismissSnackBar(): void {
	clearTimer();
	paused = false;
	currentSnack = null;
}

export function pauseSnackBarTimer(): void {
	if (!currentSnack || paused || !dismissTimer) return;
	paused = true;
	const elapsed = Date.now() - timerStartedAt;
	remainingMs = Math.max(1200, remainingMs - elapsed);
	clearTimer();
}

export function resumeSnackBarTimer(): void {
	if (!currentSnack || !paused) return;
	paused = false;
	scheduleDismiss(remainingMs || 4000);
}

export function getCurrentSnackBar(): SnackBarItem | null {
	return currentSnack;
}

export function getSnackBarAnnouncement(): string {
	return liveAnnouncement;
}
