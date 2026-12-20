<script lang="ts">
	import { browser } from '$app/environment';
	import { goto, invalidateAll } from '$app/navigation';
	import { page } from '$app/state';
	import { APP_NAME } from '$lib/constants/app';
	import { t, tw, type SupportedLocale } from '$lib/i18n';
	import { followingStore } from '$lib/stores/following.svelte';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import type { AuthUser } from '$lib/types/user';
	import AboutDialog from './AboutDialog.svelte';
	import PosterImage from './PosterImage.svelte';

	interface Props {
		id: string;
		locale: SupportedLocale;
		user: AuthUser | null;
		onOpenChange?: (isOpen: boolean) => void;
	}

	let { id, locale, user, onOpenChange }: Props = $props();

	let drawerEl: HTMLDialogElement | undefined = $state();
	let scrollerEl: HTMLDivElement | undefined = $state();
	let sheetEl: HTMLElement | undefined = $state();
	let aboutDialog: AboutDialog | undefined = $state();
	let isOpen = $state(false);
	let loggingOut = $state(false);

	const displayName = $derived.by(() => {
		if (!user) return t(locale, 'anonymousUser');
		if (user.displayName) return user.displayName;
		if (user.email) return user.email.split('@')[0] || user.email;
		return t(locale, 'anonymousUser');
	});

	const loginHref = $derived.by(() => {
		const current = `${page.url.pathname}${page.url.search}`;
		if (current === '/' || current.startsWith('/login') || current.startsWith('/auth/')) {
			return '/login';
		}
		return `/login?next=${encodeURIComponent(current)}`;
	});

	export async function open() {
		if (!drawerEl || !scrollerEl || drawerEl.open) return;
		drawerEl.showModal();
		isOpen = true;
		onOpenChange?.(true);

		if (browser && !CSS.supports('scroll-initial-target', 'nearest')) {
			scrollerEl.scrollTo({ left: scrollerEl.offsetWidth, behavior: 'instant' });
			await new Promise<void>((resolve) =>
				requestAnimationFrame(() => requestAnimationFrame(() => resolve()))
			);
		}

		scrollerEl.scrollTo({ left: 0, behavior: 'auto' });
	}

	export function close() {
		if (!drawerEl || !drawerEl.open) return;
		if (
			!scrollerEl ||
			(browser && window.matchMedia('(prefers-reduced-motion: reduce)').matches)
		) {
			closeImmediately();
			return;
		}
		scrollerEl.scrollTo({ left: scrollerEl.offsetWidth, behavior: 'auto' });
	}

	function closeImmediately() {
		if (!drawerEl) return;
		if (drawerEl.open) {
			drawerEl.close();
		}
		if (isOpen) {
			isOpen = false;
			onOpenChange?.(false);
		}
	}

	function handleBackdropClick(event: MouseEvent) {
		if (sheetEl && !sheetEl.contains(event.target as Node)) {
			close();
		}
	}

	function handleCancel(event: Event) {
		if (event.cancelable) {
			event.preventDefault();
			close();
		}
	}

	function handleDialogClose() {
		if (isOpen) {
			isOpen = false;
			onOpenChange?.(false);
		}
	}

	function handleOpenAbout() {
		closeImmediately();
		aboutDialog?.open();
	}

	async function handleLogout() {
		if (loggingOut) return;
		loggingOut = true;
		try {
			await fetch('/auth/logout', {
				method: 'POST',
				headers: { accept: 'application/json' }
			});
			userLists.clear();
			followingStore.clear();
			closeImmediately();
			showSnackBar(t(locale, 'logoutSuccess'));
			await invalidateAll();
			await goto('/');
		} catch {
			showSnackBar(t(locale, 'errorMessageGeneric'));
		} finally {
			loggingOut = false;
		}
	}

	$effect(() => {
		if (!browser || !drawerEl || !scrollerEl || !sheetEl) return;
		const dialog = drawerEl;
		const scroller = scrollerEl;
		const sheet = sheetEl;

		const visibleThreshold = Math.max(0.001, 1 / Math.max(window.innerWidth, 320));
		const observer = new IntersectionObserver(
			(entries) => {
				if (!dialog.open) return;
				const latest = entries.at(-1);
				if (!latest) return;
				if (latest.intersectionRatio < visibleThreshold) {
					closeImmediately();
				}
			},
			{ root: dialog, threshold: [visibleThreshold, 1] }
		);
		observer.observe(sheet);

		let removeScrollFallback: (() => void) | null = null;
		if (!CSS.supports('animation-timeline: scroll()')) {
			const onScroll = () => {
				const width = sheet.offsetWidth || 1;
				const ratio = Math.max(0, Math.min(1, 1 - scroller.scrollLeft / width));
				dialog.style.setProperty('--drawer-backdrop', String(ratio));
			};
			scroller.addEventListener('scroll', onScroll, { passive: true });
			removeScrollFallback = () => scroller.removeEventListener('scroll', onScroll);
		}

		return () => {
			observer.disconnect();
			removeScrollFallback?.();
		};
	});
</script>

<dialog
	bind:this={drawerEl}
	{id}
	class="drawer-dialog"
	aria-label={APP_NAME}
	onclick={handleBackdropClick}
	oncancel={handleCancel}
	onclose={handleDialogClose}
>
	<div bind:this={scrollerEl} class="drawer-scroller">
		<nav bind:this={sheetEl} class="drawer-sheet" aria-label={APP_NAME}>
			<div class="drawer-header">
				<div class="header-top">
					{#if user}
						<a
							href={`/user/${user.id}`}
							class="profile-link"
							onclick={closeImmediately}
						>
							<div class="avatar-circle">
								<PosterImage
									path={user.avatarUrl || null}
									fallbackType="account"
									alt=""
									aspectRatio="1 / 1"
									radius="var(--radius-full)"
									width={44}
									height={44}
									decorative={true}
								/>
							</div>
							<span class="drawer-username">{displayName}</span>
						</a>
					{:else}
						<div class="avatar-circle">
							<PosterImage
								path={null}
								fallbackType="account"
								alt=""
								aspectRatio="1 / 1"
								radius="var(--radius-full)"
								width={44}
								height={44}
								decorative={true}
							/>
						</div>
					{/if}

					<button
						type="button"
						class="drawer-close-btn"
						aria-label={tw(locale, 'close')}
						onclick={close}
					>
						<svg
							viewBox="0 0 24 24"
							width="20"
							height="20"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							aria-hidden="true"
						>
							<path d="M18 6 6 18M6 6l12 12" />
						</svg>
					</button>
				</div>

				{#if !user}
					<p class="drawer-username">{displayName}</p>
				{/if}
			</div>

			<ul class="drawer-list">
				<li>
					<a href="/settings" class="drawer-item" onclick={closeImmediately}>
						<svg
							viewBox="0 0 24 24"
							width="22"
							height="22"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
							aria-hidden="true"
						>
							<path
								d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"
							/>
							<circle cx="12" cy="12" r="3" />
						</svg>
						<span>{t(locale, 'settings')}</span>
					</a>
				</li>

				<li>
					<button type="button" class="drawer-item" onclick={handleOpenAbout}>
						<svg
							viewBox="0 0 24 24"
							width="22"
							height="22"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
							aria-hidden="true"
						>
							<circle cx="12" cy="12" r="10" />
							<path d="M12 16v-4" />
							<path d="M12 8h.01" />
						</svg>
						<span>{t(locale, 'about')}</span>
					</button>
				</li>

				<li class="drawer-divider" role="separator"></li>

				<li>
					{#if user}
						<button
							type="button"
							class="drawer-item"
							disabled={loggingOut}
							onclick={handleLogout}
						>
							<svg
								viewBox="0 0 24 24"
								width="22"
								height="22"
								fill="none"
								stroke="currentColor"
								stroke-width="2"
								stroke-linecap="round"
								stroke-linejoin="round"
								aria-hidden="true"
							>
								<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
								<polyline points="16 17 21 12 16 7" />
								<line x1="21" x2="9" y1="12" y2="12" />
							</svg>
							<span>{t(locale, 'logout')}</span>
						</button>
					{:else}
						<a href={loginHref} class="drawer-item" onclick={closeImmediately}>
							<svg
								viewBox="0 0 24 24"
								width="22"
								height="22"
								fill="none"
								stroke="currentColor"
								stroke-width="2"
								stroke-linecap="round"
								stroke-linejoin="round"
								aria-hidden="true"
							>
								<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" />
								<polyline points="10 17 15 12 10 7" />
								<line x1="15" x2="3" y1="12" y2="12" />
							</svg>
							<span>{t(locale, 'login')}</span>
						</a>
					{/if}
				</li>
			</ul>
		</nav>
	</div>
</dialog>

<AboutDialog bind:this={aboutDialog} {locale} />

<style>
	.drawer-dialog {
		--drawer-width: min(300px, 82dvw, calc(100dvw - 32px));
		--drawer-backdrop: 1;
		inset: 0;
		inline-size: auto;
		block-size: auto;
		max-inline-size: none;
		max-block-size: none;
		margin: 0;
		padding: 0;
		background: transparent;
		border: 0;
		overflow: visible;
	}

	.drawer-dialog:modal {
		overscroll-behavior: contain;
	}

	.drawer-dialog::backdrop {
		overflow: hidden;
		overscroll-behavior: contain;
		background: #000000;
		opacity: calc(var(--drawer-backdrop) * 0.62);
	}

	.drawer-scroller {
		position: relative;
		display: grid;
		grid-template-columns: var(--drawer-width) 100%;
		overflow-x: scroll;
		overscroll-behavior: none;
		scrollbar-width: none;
		scroll-snap-type: x mandatory;
	}

	.drawer-scroller::-webkit-scrollbar {
		display: none;
	}

	@media (prefers-reduced-motion: no-preference) {
		.drawer-scroller {
			scroll-behavior: smooth;
		}
	}

	.drawer-scroller::after {
		content: '';
		scroll-snap-align: end;
		scroll-initial-target: nearest;
	}

	.drawer-sheet {
		display: flex;
		flex-direction: column;
		block-size: 100svh;
		background-color: var(--color-surface);
		border-inline-end: 1px solid var(--color-border);
		color: var(--color-text);
		overflow-y: auto;
		scroll-snap-align: start;
		scrollbar-width: none;
	}

	@supports (animation-timeline: scroll()) {
		.drawer-dialog {
			timeline-scope: --drawer-fade;
			animation: fade-drawer-backdrop linear both;
			animation-timeline: --drawer-fade;
		}

		.drawer-scroller {
			scroll-timeline: --drawer-fade x;
		}

		@keyframes fade-drawer-backdrop {
			0% {
				--drawer-backdrop: 1;
			}
			100% {
				--drawer-backdrop: 0;
			}
		}
	}

	.drawer-header {
		display: flex;
		flex-direction: column;
		gap: var(--space-lg);
		padding: var(--space-xl) var(--space-lg) var(--space-lg);
		background-color: var(--color-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.header-top {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
	}

	.profile-link {
		display: flex;
		align-items: center;
		gap: var(--space-md);
		min-inline-size: 0;
		flex: 1 1 auto;
		border-radius: var(--radius-sm);
		color: var(--color-text);
		transition: opacity 150ms ease;
	}

	.profile-link:hover {
		opacity: 0.85;
	}

	.profile-link:hover .drawer-username {
		color: var(--color-primary);
	}

	.avatar-circle {
		inline-size: 44px;
		block-size: 44px;
		border-radius: var(--radius-full);
		overflow: hidden;
		flex-shrink: 0;
	}

	.drawer-close-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-inline-size: 36px;
		min-block-size: 36px;
		padding: var(--space-xs);
		border-radius: var(--radius-full);
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
	}

	.drawer-close-btn:hover {
		background-color: var(--color-surface);
		color: var(--color-text);
	}

	.drawer-username {
		font-size: var(--text-title-lg);
		font-weight: 700;
		color: var(--color-text);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.drawer-list {
		display: flex;
		flex-direction: column;
		list-style: none;
		padding: var(--space-sm) 0;
		margin: 0;
	}

	.drawer-item {
		box-sizing: border-box;
		inline-size: 100%;
		display: flex;
		align-items: center;
		gap: var(--space-lg);
		min-block-size: 52px;
		padding: var(--space-sm) var(--space-lg);
		border: none;
		background: transparent;
		color: var(--color-text);
		font-size: var(--text-body-lg);
		font-weight: 500;
		text-align: start;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.drawer-item svg {
		color: var(--color-text-muted);
		flex-shrink: 0;
	}

	.drawer-item:hover:not(:disabled) {
		background-color: var(--color-surface-elevated);
	}

	.drawer-item:hover:not(:disabled) svg {
		color: var(--color-primary);
	}

	.drawer-item:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	.drawer-divider {
		block-size: 1px;
		margin-block: var(--space-sm);
		background-color: var(--color-border);
	}
</style>
