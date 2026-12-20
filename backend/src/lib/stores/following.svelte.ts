import { t, type SupportedLocale } from '$lib/i18n';
import { showSnackBar } from '$lib/stores/snackbar.svelte';
import { SvelteSet } from 'svelte/reactivity';

class FollowingStore {
	followingIds = $state<Set<string>>(new SvelteSet());
	private currentUserId: string | null = null;
	private hydratedSignature = '';

	hydrate(userId: string | null, ids: string[]): void {
		const sig = userId ? `${userId}:${ids.join(',')}` : 'guest';
		if (sig === this.hydratedSignature) return;

		this.currentUserId = userId;
		this.followingIds = new SvelteSet(userId ? ids : []);
		this.hydratedSignature = sig;
	}

	clear(): void {
		this.currentUserId = null;
		this.followingIds = new SvelteSet();
		this.hydratedSignature = 'guest';
	}

	isFollowing(userId: string): boolean {
		return this.followingIds.has(userId);
	}

	async follow(targetUserId: string, locale: SupportedLocale): Promise<boolean> {
		if (!this.currentUserId || this.currentUserId === targetUserId) return false;
		if (this.followingIds.has(targetUserId)) return true;

		this.followingIds.add(targetUserId);

		try {
			const response = await fetch('/api/user/follows', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ targetUserId })
			});
			if (!response.ok) throw new Error('Follow request failed');
			return true;
		} catch {
			this.followingIds.delete(targetUserId);
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	async unfollow(targetUserId: string, locale: SupportedLocale): Promise<boolean> {
		if (!this.currentUserId) return false;
		if (!this.followingIds.has(targetUserId)) return true;

		this.followingIds.delete(targetUserId);

		try {
			const response = await fetch('/api/user/follows', {
				method: 'DELETE',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ targetUserId })
			});
			if (!response.ok) throw new Error('Unfollow request failed');
			return true;
		} catch {
			this.followingIds.add(targetUserId);
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}
}

export const followingStore = new FollowingStore();
