import type { MediaType } from './tmdb';

export type ImdbRowStatus = 'pending' | 'active' | 'success' | 'failed';
export type ImdbImportMode = 'watchlist' | 'rates';

export interface ImdbParsedRow {
	imdbId: string;
	title: string;
	rating: number | null;
	ratedDate: string | null;
}

export interface ImdbParsedCsv {
	rows: ImdbParsedRow[];
	isRateList: boolean;
}

export interface TmdbConnectedAccount {
	username: string;
	name: string;
	avatarUrl: string | null;
}

export type TmdbImportStage =
	| 'fetchingWatchlist'
	| 'fetchingRateslist'
	| 'fetchingEpisodes'
	| 'uploadingCloud';

export interface TmdbImportTitlePayload {
	tmdbId: number;
	mediaType: MediaType;
	name: string;
	posterPath: string | null;
	voteAverage: number;
	rating?: number;
	ratedDate?: string | null;
}

export interface TmdbImportEpisodePayload {
	episodeTmdbId: number;
	showTmdbId: number;
	seasonNumber: number;
	episodeNumber: number;
	rating: number;
	ratedDate: string;
}

export type TmdbImportStepRequest =
	| { step: 'watchlist' }
	| { step: 'rates' }
	| { step: 'episodes' }
	| {
			step: 'upload';
			watchlist?: TmdbImportTitlePayload[];
			rates?: TmdbImportTitlePayload[];
			ratedKeys?: string[];
			episodes?: TmdbImportEpisodePayload[];
			finalize?: boolean;
	  };

export type TmdbImportStepResponse =
	| { step: 'watchlist'; items: TmdbImportTitlePayload[] }
	| { step: 'rates'; items: TmdbImportTitlePayload[] }
	| { step: 'episodes'; items: TmdbImportEpisodePayload[] }
	| { step: 'upload'; processed: number; finalized: boolean };
