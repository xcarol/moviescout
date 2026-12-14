import { MAX_PINNED_TITLES } from '$lib/constants/app';
import { t, type SupportedLocale } from '$lib/i18n';
import { showSnackBar } from '$lib/stores/snackbar.svelte';
import type { MediaType } from '$lib/types/tmdb';
import type { AuthUser, UserEpisodeRating, UserTitleEntry } from '$lib/types/user';

export interface TitleActionTarget {
	id: number;
	mediaType: MediaType;
	title: string;
	posterPath: string | null;
	voteAverage: number;
}

export interface EpisodeRatingTarget {
	episodeTmdbId: number;
	showTmdbId: number;
	seasonNumber: number;
	episodeNumber: number;
}

export function titleKey(mediaType: MediaType, tmdbId: number): string {
	return `${mediaType}_${tmdbId}`;
}

export function episodePosKey(
	showTmdbId: number,
	seasonNumber: number,
	episodeNumber: number
): string {
	return `${showTmdbId}_${seasonNumber}_${episodeNumber}`;
}

class UserListsStore {
	user = $state<AuthUser | null>(null);
	watchlistByKey = $state<Record<string, UserTitleEntry>>({});
	ratesByKey = $state<Record<string, UserTitleEntry>>({});
	episodesById = $state<Record<number, UserEpisodeRating>>({});
	episodesByPos = $state<Record<string, UserEpisodeRating>>({});

	private hydratedSignature = '';

	readonly isLoggedIn = $derived(this.user !== null);

	readonly watchlistItems = $derived.by(() => {
		return Object.values(this.watchlistByKey).sort((a, b) =>
			a.createdAt.localeCompare(b.createdAt)
		);
	});

	readonly pinnedItems = $derived.by(() => {
		return this.watchlistItems.filter((entry) => entry.isPinned);
	});

	readonly ratesItems = $derived.by(() => {
		return Object.values(this.ratesByKey).sort((a, b) =>
			a.createdAt.localeCompare(b.createdAt)
		);
	});

	hydrate(payload: {
		user: AuthUser | null;
		watchlist: UserTitleEntry[];
		rateslist: UserTitleEntry[];
		episodeRatings: UserEpisodeRating[];
	}): void {
		const sig = payload.user
			? `${payload.user.id}:${payload.watchlist.length}:${payload.rateslist.length}:${payload.episodeRatings.length}`
			: 'guest';

		this.user = payload.user;

		if (!payload.user) {
			if (this.hydratedSignature !== 'guest') {
				this.watchlistByKey = {};
				this.ratesByKey = {};
				this.episodesById = {};
				this.episodesByPos = {};
				this.hydratedSignature = 'guest';
			}
			return;
		}

		const nextWatchlist: Record<string, UserTitleEntry> = {};
		for (const item of payload.watchlist) {
			nextWatchlist[titleKey(item.mediaType, item.tmdbId)] = { ...item };
		}

		const nextRates: Record<string, UserTitleEntry> = {};
		for (const item of payload.rateslist) {
			nextRates[titleKey(item.mediaType, item.tmdbId)] = { ...item };
		}

		const nextEpById: Record<number, UserEpisodeRating> = {};
		const nextEpByPos: Record<string, UserEpisodeRating> = {};
		for (const ep of payload.episodeRatings) {
			const copy = { ...ep };
			nextEpById[ep.episodeTmdbId] = copy;
			nextEpByPos[episodePosKey(ep.showTmdbId, ep.seasonNumber, ep.episodeNumber)] = copy;
		}

		this.watchlistByKey = nextWatchlist;
		this.ratesByKey = nextRates;
		this.episodesById = nextEpById;
		this.episodesByPos = nextEpByPos;
		this.hydratedSignature = sig;
	}

	clear(): void {
		this.user = null;
		this.watchlistByKey = {};
		this.ratesByKey = {};
		this.episodesById = {};
		this.episodesByPos = {};
		this.hydratedSignature = 'guest';
	}

	getWatchlistEntry(mediaType: MediaType, tmdbId: number): UserTitleEntry | null {
		return this.watchlistByKey[titleKey(mediaType, tmdbId)] ?? null;
	}

	isInWatchlist(mediaType: MediaType, tmdbId: number): boolean {
		return titleKey(mediaType, tmdbId) in this.watchlistByKey;
	}

	getRateEntry(mediaType: MediaType, tmdbId: number): UserTitleEntry | null {
		return this.ratesByKey[titleKey(mediaType, tmdbId)] ?? null;
	}

	isRatedOrSeen(mediaType: MediaType, tmdbId: number): boolean {
		const entry = this.getRateEntry(mediaType, tmdbId);
		return entry !== null && entry.rating > 0;
	}

	getEpisodeEntry(
		episodeTmdbId: number,
		showTmdbId?: number,
		seasonNumber?: number,
		episodeNumber?: number
	): UserEpisodeRating | null {
		if (episodeTmdbId > 0 && episodeTmdbId in this.episodesById) {
			return this.episodesById[episodeTmdbId];
		}
		if (
			showTmdbId !== undefined &&
			seasonNumber !== undefined &&
			episodeNumber !== undefined
		) {
			return (
				this.episodesByPos[episodePosKey(showTmdbId, seasonNumber, episodeNumber)] ?? null
			);
		}
		return null;
	}

	async toggleWatchlist(
		target: TitleActionTarget,
		locale: SupportedLocale
	): Promise<boolean> {
		if (!this.user) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return false;
		}

		const key = titleKey(target.mediaType, target.id);
		const previous = this.watchlistByKey[key];
		const adding = !previous;

		if (adding) {
			const nowIso = new Date().toISOString();
			this.watchlistByKey = {
				...this.watchlistByKey,
				[key]: {
					tmdbId: target.id,
					mediaType: target.mediaType,
					name: target.title,
					posterPath: target.posterPath,
					voteAverage: target.voteAverage,
					rating: 0,
					isPinned: false,
					notifyNewSeasons: false,
					lastNotifiedSeason: 0,
					createdAt: nowIso,
					ratedDate: ''
				}
			};
		} else {
			const rest = { ...this.watchlistByKey };
			delete rest[key];
			this.watchlistByKey = rest;
		}

		try {
			const response = await fetch('/api/user/watchlist', {
				method: adding ? 'POST' : 'DELETE',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify(
					adding
						? {
								tmdbId: target.id,
								mediaType: target.mediaType,
								name: target.title,
								posterPath: target.posterPath,
								voteAverage: target.voteAverage
							}
						: {
								tmdbId: target.id,
								mediaType: target.mediaType
							}
				)
			});

			if (!response.ok) {
				throw new Error('Request failed');
			}
			return true;
		} catch {
			if (previous) {
				this.watchlistByKey = { ...this.watchlistByKey, [key]: previous };
			} else {
				const rest = { ...this.watchlistByKey };
				delete rest[key];
				this.watchlistByKey = rest;
			}
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	async togglePin(
		mediaType: MediaType,
		tmdbId: number,
		locale: SupportedLocale
	): Promise<boolean> {
		if (!this.user) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return false;
		}

		const key = titleKey(mediaType, tmdbId);
		const current = this.watchlistByKey[key];
		if (!current) return false;

		const nextPinned = !current.isPinned;
		if (nextPinned && this.pinnedItems.length >= MAX_PINNED_TITLES) {
			showSnackBar(t(locale, 'pinLimitReached'));
			return false;
		}

		this.watchlistByKey = {
			...this.watchlistByKey,
			[key]: { ...current, isPinned: nextPinned }
		};

		try {
			const response = await fetch('/api/user/watchlist', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					tmdbId,
					mediaType,
					isPinned: nextPinned
				})
			});

			if (!response.ok) {
				const errPayload = (await response.json().catch(() => ({}))) as {
					error?: string;
				};
				this.watchlistByKey = {
					...this.watchlistByKey,
					[key]: current
				};
				if (response.status === 409 || errPayload.error === 'PIN_LIMIT_REACHED') {
					showSnackBar(t(locale, 'pinLimitReached'));
				} else {
					showSnackBar(t(locale, 'errorMessageGeneric'));
				}
				return false;
			}
			return true;
		} catch {
			this.watchlistByKey = {
				...this.watchlistByKey,
				[key]: current
			};
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	async setTitleRating(
		target: TitleActionTarget,
		rating: number,
		locale: SupportedLocale
	): Promise<{ ok: boolean; wasAlreadyNotifying: boolean }> {
		if (!this.user) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return { ok: false, wasAlreadyNotifying: false };
		}

		const key = titleKey(target.mediaType, target.id);
		const prevRate = this.ratesByKey[key];
		const prevWatch = this.watchlistByKey[key];
		const wasAlreadyNotifying = Boolean(prevRate?.notifyNewSeasons);

		if (rating <= 0) {
			const restRates = { ...this.ratesByKey };
			delete restRates[key];
			this.ratesByKey = restRates;

			try {
				const response = await fetch('/api/user/rates', {
					method: 'DELETE',
					headers: { 'content-type': 'application/json' },
					body: JSON.stringify({
						tmdbId: target.id,
						mediaType: target.mediaType
					})
				});
				if (!response.ok) throw new Error('Delete failed');
				return { ok: true, wasAlreadyNotifying };
			} catch {
				if (prevRate) {
					this.ratesByKey = { ...this.ratesByKey, [key]: prevRate };
				}
				showSnackBar(t(locale, 'errorMessageGeneric'));
				return { ok: false, wasAlreadyNotifying };
			}
		}

		const nowIso = new Date().toISOString();
		const optimisticEntry: UserTitleEntry = {
			tmdbId: target.id,
			mediaType: target.mediaType,
			name: target.title || prevRate?.name || prevWatch?.name || '',
			posterPath: target.posterPath ?? prevRate?.posterPath ?? prevWatch?.posterPath ?? null,
			voteAverage: target.voteAverage || prevRate?.voteAverage || prevWatch?.voteAverage || 0,
			rating,
			isPinned: false,
			notifyNewSeasons: wasAlreadyNotifying,
			lastNotifiedSeason: prevRate?.lastNotifiedSeason ?? prevWatch?.lastNotifiedSeason ?? 0,
			createdAt: prevRate?.createdAt || nowIso,
			ratedDate: nowIso
		};

		this.ratesByKey = {
			...this.ratesByKey,
			[key]: optimisticEntry
		};

		if (prevWatch) {
			const restWatch = { ...this.watchlistByKey };
			delete restWatch[key];
			this.watchlistByKey = restWatch;
		}

		try {
			const response = await fetch('/api/user/rates', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					tmdbId: target.id,
					mediaType: target.mediaType,
					rating,
					name: optimisticEntry.name,
					posterPath: optimisticEntry.posterPath,
					voteAverage: optimisticEntry.voteAverage,
					notifyNewSeasons: optimisticEntry.notifyNewSeasons,
					ratedDate: nowIso
				})
			});

			if (!response.ok) throw new Error('Rate save failed');
			return { ok: true, wasAlreadyNotifying };
		} catch {
			if (prevRate) {
				this.ratesByKey = { ...this.ratesByKey, [key]: prevRate };
			} else {
				const restRates = { ...this.ratesByKey };
				delete restRates[key];
				this.ratesByKey = restRates;
			}
			if (prevWatch) {
				this.watchlistByKey = { ...this.watchlistByKey, [key]: prevWatch };
			}
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return { ok: false, wasAlreadyNotifying };
		}
	}

	async setNotifyNewSeasons(
		mediaType: MediaType,
		tmdbId: number,
		notifyNewSeasons: boolean,
		locale: SupportedLocale
	): Promise<boolean> {
		if (!this.user) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return false;
		}

		const key = titleKey(mediaType, tmdbId);
		const current = this.ratesByKey[key];
		if (!current) return false;

		this.ratesByKey = {
			...this.ratesByKey,
			[key]: { ...current, notifyNewSeasons }
		};

		try {
			const response = await fetch('/api/user/rates', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					tmdbId,
					mediaType,
					notifyNewSeasons
				})
			});
			if (!response.ok) throw new Error('Notify update failed');
			return true;
		} catch {
			this.ratesByKey = {
				...this.ratesByKey,
				[key]: current
			};
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}

	async toggleNotifyNewSeasons(
		mediaType: MediaType,
		tmdbId: number,
		locale: SupportedLocale
	): Promise<boolean> {
		const current = this.getRateEntry(mediaType, tmdbId);
		if (!current) return false;
		return this.setNotifyNewSeasons(mediaType, tmdbId, !current.notifyNewSeasons, locale);
	}

	async setEpisodeRating(
		target: EpisodeRatingTarget,
		rating: number,
		locale: SupportedLocale
	): Promise<boolean> {
		if (!this.user) {
			showSnackBar(t(locale, 'signInToWatchlist'));
			return false;
		}

		const posKey = episodePosKey(
			target.showTmdbId,
			target.seasonNumber,
			target.episodeNumber
		);
		const prevById = this.episodesById[target.episodeTmdbId];
		const prevByPos = this.episodesByPos[posKey];

		if (rating <= 0) {
			const restById = { ...this.episodesById };
			delete restById[target.episodeTmdbId];
			this.episodesById = restById;

			const restByPos = { ...this.episodesByPos };
			delete restByPos[posKey];
			this.episodesByPos = restByPos;

			try {
				const response = await fetch('/api/user/episodes', {
					method: 'DELETE',
					headers: { 'content-type': 'application/json' },
					body: JSON.stringify({
						episodeTmdbId: target.episodeTmdbId
					})
				});
				if (!response.ok) throw new Error('Episode rating delete failed');
				return true;
			} catch {
				if (prevById) {
					this.episodesById = { ...this.episodesById, [target.episodeTmdbId]: prevById };
				}
				if (prevByPos) {
					this.episodesByPos = { ...this.episodesByPos, [posKey]: prevByPos };
				}
				showSnackBar(t(locale, 'errorMessageGeneric'));
				return false;
			}
		}

		const nowIso = new Date().toISOString();
		const entry: UserEpisodeRating = {
			episodeTmdbId: target.episodeTmdbId,
			showTmdbId: target.showTmdbId,
			seasonNumber: target.seasonNumber,
			episodeNumber: target.episodeNumber,
			rating,
			ratedDate: nowIso
		};

		this.episodesById = {
			...this.episodesById,
			[target.episodeTmdbId]: entry
		};
		this.episodesByPos = {
			...this.episodesByPos,
			[posKey]: entry
		};

		try {
			const response = await fetch('/api/user/episodes', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					episodeTmdbId: target.episodeTmdbId,
					showTmdbId: target.showTmdbId,
					seasonNumber: target.seasonNumber,
					episodeNumber: target.episodeNumber,
					rating
				})
			});
			if (!response.ok) throw new Error('Episode rating save failed');
			return true;
		} catch {
			if (prevById) {
				this.episodesById = { ...this.episodesById, [target.episodeTmdbId]: prevById };
			} else {
				const restById = { ...this.episodesById };
				delete restById[target.episodeTmdbId];
				this.episodesById = restById;
			}
			if (prevByPos) {
				this.episodesByPos = { ...this.episodesByPos, [posKey]: prevByPos };
			} else {
				const restByPos = { ...this.episodesByPos };
				delete restByPos[posKey];
				this.episodesByPos = restByPos;
			}
			showSnackBar(t(locale, 'errorMessageGeneric'));
			return false;
		}
	}
}

export const userLists = new UserListsStore();
