import type { MediaType } from './tmdb';

export type RatingFilterMode = 'all' | 'rated' | 'seen' | 'following';

export interface AuthUser {
	id: string;
	email: string;
	displayName: string;
	avatarUrl: string;
}

export interface UserProfile {
	id: string;
	username: string;
	avatarUrl: string;
	providersString: string;
	isPublic: boolean;
}

export interface UserTitleEntry {
	tmdbId: number;
	mediaType: MediaType;
	name: string;
	posterPath: string | null;
	voteAverage: number;
	rating: number;
	isPinned: boolean;
	notifyNewSeasons: boolean;
	lastNotifiedSeason: number;
	createdAt: string;
	ratedDate: string;
}

export interface UserEpisodeRating {
	episodeTmdbId: number;
	showTmdbId: number;
	seasonNumber: number;
	episodeNumber: number;
	rating: number;
	ratedDate: string;
}

export interface CommunityUserSummary {
	id: string;
	username: string;
	avatarUrl: string;
	isPublic: boolean;
	createdAt?: string;
}

export interface PublicUserProfileDetails {
	profile: CommunityUserSummary | null;
	isPublic: boolean;
	isSelf: boolean;
	watchlistCount: number;
	rateslistCount: number;
	pinnedTitles: UserTitleEntry[];
	latestRatedTitles: UserTitleEntry[];
}

export interface TitleComment {
	id: string;
	userId: string;
	username: string | null;
	authorIsPublic: boolean;
	tmdbId: number;
	mediaType: MediaType;
	comment: string;
	isPublic: boolean;
	createdAt: string;
	updatedAt: string;
}
