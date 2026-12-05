import type { ArbMessageKey } from '$lib/i18n/generated/keys';
import type {
	DiscoveryDuration,
	DiscoveryEpoch,
	DiscoveryMode,
	DiscoveryOptions,
	DiscoveryTheme
} from '$lib/types/tmdb';

export interface DiscoveryThemeDefinition {
	theme: DiscoveryTheme;
	emoji: string;
	labelKey: ArbMessageKey;
	movieGenreIds: readonly number[];
	tvGenreIds: readonly number[];
	keywordIds: readonly number[];
}

export const DISCOVERY_THEMES: readonly DiscoveryTheme[] = [
	'any',
	'space',
	'timeTravel',
	'dystopiaAi',
	'heist',
	'whodunit',
	'psychologicalThriller',
	'superhero',
	'zombiesApocalypse',
	'supernatural',
	'medievalFantasy',
	'war',
	'adrenalineAction',
	'comedy',
	'tearjerkerDrama',
	'survivalAdventure',
	'filmNoirMafia'
] as const;

export const DISCOVERY_MODES: readonly DiscoveryMode[] = [
	'forYou',
	'hiddenGems',
	'topRated',
	'newReleases'
] as const;

export const DISCOVERY_EPOCHS: readonly DiscoveryEpoch[] = [
	'all',
	'e2020s',
	'e2010s',
	'e2000s',
	'e80s90s',
	'classics'
] as const;

export const DISCOVERY_DURATIONS: readonly DiscoveryDuration[] = [
	'any',
	'shortFilm',
	'short',
	'standard',
	'epic'
] as const;

export const DISCOVERY_THEME_DEFINITIONS: Record<DiscoveryTheme, DiscoveryThemeDefinition> = {
	any: {
		theme: 'any',
		emoji: '✨',
		labelKey: 'discoveryThemeAny',
		movieGenreIds: [],
		tvGenreIds: [],
		keywordIds: []
	},
	space: {
		theme: 'space',
		emoji: '🚀',
		labelKey: 'discoveryThemeSpace',
		movieGenreIds: [878],
		tvGenreIds: [10765],
		keywordIds: [9882, 3801, 4565, 9951, 161176, 2199, 209714]
	},
	timeTravel: {
		theme: 'timeTravel',
		emoji: '⏳',
		labelKey: 'discoveryThemeTimeTravel',
		movieGenreIds: [878],
		tvGenreIds: [10765],
		keywordIds: [4379, 207317, 285775, 18035, 9798, 163053]
	},
	dystopiaAi: {
		theme: 'dystopiaAi',
		emoji: '🤖',
		labelKey: 'discoveryThemeDystopiaAi',
		movieGenreIds: [878],
		tvGenreIds: [10765],
		keywordIds: [4563, 310, 12190, 4776, 4458, 2227]
	},
	heist: {
		theme: 'heist',
		emoji: '💰',
		labelKey: 'discoveryThemeHeist',
		movieGenreIds: [80],
		tvGenreIds: [80],
		keywordIds: [10051, 642, 9714, 10053, 11134]
	},
	whodunit: {
		theme: 'whodunit',
		emoji: '🔍',
		labelKey: 'discoveryThemeWhodunit',
		movieGenreIds: [9648],
		tvGenreIds: [9648],
		keywordIds: [210024, 9713, 703, 9826, 209174]
	},
	psychologicalThriller: {
		theme: 'psychologicalThriller',
		emoji: '🔪',
		labelKey: 'discoveryThemePsychologicalThriller',
		movieGenreIds: [53],
		tvGenreIds: [9648, 80],
		keywordIds: [12554, 10714, 1852, 9840, 10700]
	},
	superhero: {
		theme: 'superhero',
		emoji: '🦸',
		labelKey: 'discoveryThemeSuperhero',
		movieGenreIds: [28, 878],
		tvGenreIds: [10759, 10765],
		keywordIds: [9715, 9717, 180547, 229266]
	},
	zombiesApocalypse: {
		theme: 'zombiesApocalypse',
		emoji: '🧟',
		labelKey: 'discoveryThemeZombiesApocalypse',
		movieGenreIds: [27],
		tvGenreIds: [10765],
		keywordIds: [12377, 186565, 209594, 10349]
	},
	supernatural: {
		theme: 'supernatural',
		emoji: '👻',
		labelKey: 'discoveryThemeSupernatural',
		movieGenreIds: [27],
		tvGenreIds: [9648, 10765],
		keywordIds: [10224, 9712, 9716, 9726, 10683]
	},
	medievalFantasy: {
		theme: 'medievalFantasy',
		emoji: '⚔️',
		labelKey: 'discoveryThemeMedievalFantasy',
		movieGenreIds: [14],
		tvGenreIds: [10765],
		keywordIds: [4152, 1701, 11417, 13084, 14758]
	},
	war: {
		theme: 'war',
		emoji: '🎖️',
		labelKey: 'discoveryThemeWar',
		movieGenreIds: [10752],
		tvGenreIds: [10768],
		keywordIds: [1956, 6091, 5619, 1826, 10322, 2956]
	},
	adrenalineAction: {
		theme: 'adrenalineAction',
		emoji: '🏎️',
		labelKey: 'discoveryThemeAdrenalineAction',
		movieGenreIds: [28],
		tvGenreIds: [10759],
		keywordIds: [818, 779, 5565, 9825, 9748]
	},
	comedy: {
		theme: 'comedy',
		emoji: '😂',
		labelKey: 'discoveryThemeComedy',
		movieGenreIds: [35],
		tvGenreIds: [35],
		keywordIds: [9727, 10292, 9724]
	},
	tearjerkerDrama: {
		theme: 'tearjerkerDrama',
		emoji: '💔',
		labelKey: 'discoveryThemeTearjerkerDrama',
		movieGenreIds: [18],
		tvGenreIds: [18],
		keywordIds: [12392, 242698, 225571]
	},
	survivalAdventure: {
		theme: 'survivalAdventure',
		emoji: '🏝️',
		labelKey: 'discoveryThemeSurvivalAdventure',
		movieGenreIds: [12],
		tvGenreIds: [10759],
		keywordIds: [10349, 4426, 10085, 2673]
	},
	filmNoirMafia: {
		theme: 'filmNoirMafia',
		emoji: '🕵️',
		labelKey: 'discoveryThemeFilmNoirMafia',
		movieGenreIds: [80],
		tvGenreIds: [80],
		keywordIds: [10756, 9706, 10183, 10084, 10754]
	}
};

export const DISCOVERY_MODE_LABEL_KEYS: Record<DiscoveryMode, ArbMessageKey> = {
	forYou: 'discoveryModeForYou',
	hiddenGems: 'discoveryModeHiddenGems',
	topRated: 'discoveryModeTopRated',
	newReleases: 'discoveryModeNewReleases'
};

export const DISCOVERY_EPOCH_LABEL_KEYS: Record<DiscoveryEpoch, ArbMessageKey> = {
	all: 'discoveryEpochAll',
	e2020s: 'discoveryEpoch2020s',
	e2010s: 'discoveryEpoch2010s',
	e2000s: 'discoveryEpoch2000s',
	e80s90s: 'discoveryEpoch80s90s',
	classics: 'discoveryEpochClassics'
};

export const DISCOVERY_DURATION_LABEL_KEYS: Record<DiscoveryDuration, ArbMessageKey> = {
	any: 'discoveryDurationAny',
	shortFilm: 'discoveryDurationShortFilm',
	short: 'discoveryDurationShort',
	standard: 'discoveryDurationStandard',
	epic: 'discoveryDurationEpic'
};

export const VALID_TV_GENRES = new Set<number>([
	10759, 16, 35, 80, 99, 18, 10751, 10762, 9648, 10763, 10764, 10765, 10766, 10767, 10768, 37
]);

export const VALID_MOVIE_GENRES = new Set<number>([
	28, 12, 16, 35, 80, 99, 18, 10751, 14, 36, 27, 10402, 9648, 10749, 878, 10770, 53, 10752, 37
]);

export const MOVIE_TO_TV_GENRE_MAP: Record<number, number> = {
	28: 10759,
	12: 10759,
	878: 10765,
	14: 10765,
	10752: 10768,
	36: 10768,
	27: 9648,
	53: 80
};

export function toTvGenre(id: number): number | null {
	if (VALID_TV_GENRES.has(id)) return id;
	return MOVIE_TO_TV_GENRE_MAP[id] ?? null;
}

export function toMovieGenre(id: number): number | null {
	if (VALID_MOVIE_GENRES.has(id)) return id;
	if (id === 10759) return 28;
	if (id === 10765) return 878;
	if (id === 10768) return 10752;
	return null;
}

export const DEFAULT_DISCOVERY_OPTIONS: DiscoveryOptions = {
	theme: 'any',
	mode: 'forYou',
	epoch: 'all',
	duration: 'any',
	filterByProviders: false
};

const THEME_SET = new Set<string>(DISCOVERY_THEMES);
const MODE_SET = new Set<string>(DISCOVERY_MODES);
const EPOCH_SET = new Set<string>(DISCOVERY_EPOCHS);
const DURATION_SET = new Set<string>(DISCOVERY_DURATIONS);

export function isDiscoveryTheme(val: unknown): val is DiscoveryTheme {
	return typeof val === 'string' && THEME_SET.has(val);
}

export function isDiscoveryMode(val: unknown): val is DiscoveryMode {
	return typeof val === 'string' && MODE_SET.has(val);
}

export function isDiscoveryEpoch(val: unknown): val is DiscoveryEpoch {
	return typeof val === 'string' && EPOCH_SET.has(val);
}

export function isDiscoveryDuration(val: unknown): val is DiscoveryDuration {
	return typeof val === 'string' && DURATION_SET.has(val);
}

export function isDefaultDiscoveryOptions(options: DiscoveryOptions): boolean {
	return (
		options.theme === DEFAULT_DISCOVERY_OPTIONS.theme &&
		options.mode === DEFAULT_DISCOVERY_OPTIONS.mode &&
		options.epoch === DEFAULT_DISCOVERY_OPTIONS.epoch &&
		options.duration === DEFAULT_DISCOVERY_OPTIONS.duration &&
		options.filterByProviders === DEFAULT_DISCOVERY_OPTIONS.filterByProviders
	);
}

export function hasDiscoverySearchParams(searchParams: URLSearchParams): boolean {
	return (
		searchParams.has('theme') ||
		searchParams.has('mode') ||
		searchParams.has('epoch') ||
		searchParams.has('duration') ||
		searchParams.has('providers')
	);
}

export function parseDiscoverySearchParams(
	searchParams: URLSearchParams,
	fallback: DiscoveryOptions = DEFAULT_DISCOVERY_OPTIONS
): DiscoveryOptions {
	const rawTheme = searchParams.get('theme');
	const rawMode = searchParams.get('mode');
	const rawEpoch = searchParams.get('epoch');
	const rawDuration = searchParams.get('duration');
	const rawProviders = searchParams.get('providers');

	return {
		theme: isDiscoveryTheme(rawTheme) ? rawTheme : fallback.theme,
		mode: isDiscoveryMode(rawMode) ? rawMode : fallback.mode,
		epoch: isDiscoveryEpoch(rawEpoch) ? rawEpoch : fallback.epoch,
		duration: isDiscoveryDuration(rawDuration) ? rawDuration : fallback.duration,
		filterByProviders:
			rawProviders === '1' || rawProviders === 'true'
				? true
				: rawProviders === '0' || rawProviders === 'false'
					? false
					: fallback.filterByProviders
	};
}

export function toDiscoverySearchParams(options: DiscoveryOptions): URLSearchParams {
	const params = new URLSearchParams();
	if (options.theme !== DEFAULT_DISCOVERY_OPTIONS.theme) {
		params.set('theme', options.theme);
	}
	if (options.mode !== DEFAULT_DISCOVERY_OPTIONS.mode) {
		params.set('mode', options.mode);
	}
	if (options.epoch !== DEFAULT_DISCOVERY_OPTIONS.epoch) {
		params.set('epoch', options.epoch);
	}
	if (options.duration !== DEFAULT_DISCOVERY_OPTIONS.duration) {
		params.set('duration', options.duration);
	}
	if (options.filterByProviders) {
		params.set('providers', '1');
	}
	return params;
}

export function sanitizeDiscoveryOptions(raw: unknown): DiscoveryOptions | null {
	if (!raw || typeof raw !== 'object') return null;
	const rec = raw as Record<string, unknown>;
	return {
		theme: isDiscoveryTheme(rec.theme) ? rec.theme : DEFAULT_DISCOVERY_OPTIONS.theme,
		mode: isDiscoveryMode(rec.mode) ? rec.mode : DEFAULT_DISCOVERY_OPTIONS.mode,
		epoch: isDiscoveryEpoch(rec.epoch) ? rec.epoch : DEFAULT_DISCOVERY_OPTIONS.epoch,
		duration: isDiscoveryDuration(rec.duration)
			? rec.duration
			: DEFAULT_DISCOVERY_OPTIONS.duration,
		filterByProviders: Boolean(rec.filterByProviders)
	};
}

export function parseDiscoveryCookie(rawCookie?: string | null): DiscoveryOptions | null {
	if (!rawCookie || !rawCookie.trim()) return null;
	try {
		const parsed = JSON.parse(rawCookie);
		return sanitizeDiscoveryOptions(parsed);
	} catch {
		const params = new URLSearchParams(rawCookie);
		if (!hasDiscoverySearchParams(params)) return null;
		return parseDiscoverySearchParams(params);
	}
}

export function serializeDiscoveryCookie(options: DiscoveryOptions): string {
	return JSON.stringify({
		theme: options.theme,
		mode: options.mode,
		epoch: options.epoch,
		duration: options.duration,
		filterByProviders: options.filterByProviders
	});
}

export function parseProvidersCookie(rawCookie?: string | null): number[] {
	if (!rawCookie || !rawCookie.trim()) return [];
	const seen = new Set<number>();
	for (const part of rawCookie.split(',')) {
		const id = Number.parseInt(part.trim(), 10);
		if (Number.isSafeInteger(id) && id > 0) {
			seen.add(id);
		}
	}
	return Array.from(seen);
}

export function serializeProvidersCookie(ids: readonly number[]): string {
	const unique = Array.from(
		new Set(ids.filter((id) => Number.isSafeInteger(id) && id > 0))
	);
	return unique.join(',');
}
