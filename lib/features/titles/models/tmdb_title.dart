import 'package:moviescout/core/utils/url_constants.dart';
import 'dart:convert';
import 'package:moviescout/features/titles/models/tmdb_item.dart';
import 'package:moviescout/core/utils/api_constants.dart';
import 'package:moviescout/core/utils/app_constants.dart';

// ignore_for_file: constant_identifier_names, unused_element

import 'package:moviescout/features/discovery/models/tmdb_genre.dart';
import 'package:moviescout/features/people/models/tmdb_person.dart';
import 'package:moviescout/features/settings/models/tmdb_providers.dart';
import 'package:moviescout/features/discovery/services/tmdb_genre_service.dart';
import 'package:moviescout/features/seasons/models/tmdb_episode.dart';
import 'package:moviescout/core/services/error_service.dart';

class TmdbTitleFields {
  static const String adult = 'adult';
  static const String backdropPath = 'backdrop_path';
  static const String belongsToCollection = 'belongs_to_collection';
  static const String budget = 'budget';
  static const String genres = 'genres';
  static const String genreIds = 'genre_ids';
  static const String keywordIds = 'keyword_ids';
  static const String flatrateProviderIds = 'flatrate_provider_ids';
  static const String homepage = 'homepage';
  static const String certification = 'certification';
  static const String externalIds = 'external_ids';
  static const String id = 'id';
  static const String imdbId = 'imdb_id';
  static const String originCountry = 'origin_country';
  static const String originalLanguage = 'original_language';
  static const String originalTitle = 'original_title';
  static const String overview = 'overview';
  static const String popularity = 'popularity';
  static const String posterPath = 'poster_path';
  static const String productionCompanies = 'production_companies';
  static const String productionCountries = 'production_countries';
  static const String releaseDate = 'release_date';
  static const String rating = 'rating';
  static const String recommendations = 'recommendations';
  static const String accountRating = 'account_rating';
  static const String accountRatingDate = 'created_at';
  static const String accountRatingValue = 'value';
  static const String revenue = 'revenue';
  static const String runtime = 'runtime';
  static const String spokenLanguages = 'spoken_languages';
  static const String status = 'status';
  static const String tagline = 'tagline';
  static const String title = 'title';
  static const String video = 'video';
  static const String voteAverage = 'vote_average';
  static const String voteCount = 'vote_count';

  // Only in tv series
  static const String createdBy = 'created_by';
  static const String episodeRunTime = 'episode_run_time';
  static const String firstAirDate = 'first_air_date';
  static const String inProduction = 'in_production';
  static const String languages = 'languages';
  static const String lastAirDate = 'last_air_date';
  static const String lastEpisodeToAir = 'last_episode_to_air';
  static const String name = 'name';
  static const String nextEpisodeToAir = 'next_episode_to_air';
  static const String airDate = 'air_date';
  static const String networks = 'networks';
  static const String numberOfEpisodes = 'number_of_episodes';
  static const String numberOfSeasons = 'number_of_seasons';
  static const String originalName = 'original_name';
  static const String seasons = 'seasons';
  static const String type = 'type';

  // People
  static const String credits = 'credits';
  static const String aggregateCredits = 'aggregate_credits';
  static const String cast = 'cast';
  static const String character = 'character';
  static const String job = 'job';
  static const String department = 'department';

  // Custom
  static const String listName = 'list_name';
  static const String lastUpdated = 'last_updated';
  static const String mediaType = 'media_type';
  static const String providers = 'providers';
  static const String isPinned = 'is_pinned';
  static const String notifyNewSeasons = 'notify_new_seasons';
  static const String images = 'images';
  static const String videos = 'videos';
  static const String key = 'key';
  static const String site = 'site';
  static const String isSearchResult = 'is_search_result';
  static const String iso6391 = 'iso_639_1';
  static const String lastNotifiedSeason = 'last_notified_season';
  static const String omdbRatings = 'omdb_ratings';
}

class TitleStatus {
  static const String rumored = 'Rumored';
  static const String planned = 'Planned';
  static const String inProduction = 'In Production';
  static const String postProduction = 'Post Production';
  static const String released = 'Released';
  static const String canceled = 'Canceled';
  static const String returning = 'Returning Series';
  static const String ended = 'Ended';
  static const String pilot = 'Pilot';
}

class TvShowType {
  static const String scripted = 'Scripted';
  static const String miniseries = 'Miniseries';
  static const String documentary = 'Documentary';
  static const String reality = 'Reality';
  static const String talkShow = 'Talk Show';
  static const String news = 'News';
  static const String video = 'Video';
}

class SortOption {
  static const alphabetically = 'alphabetically';
  static const rating = 'rating';
  static const userRating = 'userRating';
  static const releaseDate = 'releaseDate';
  static const runtime = 'runtime';
  static const dateRated = 'dateRated';
  static const addedOrder = 'addedOrder';
  static const relevance = 'relevance';
}

class TmdbTitle implements TmdbItem {
  @override
  int tmdbId = 0;

  @override
  String name = '';
  String originalName = '';
  String originalLanguage = '';
  String overview = '';
  String tagline = '';
  String status = '';
  String mediaType = '';
  String imdbId = '';
  String homepage = '';
  String certification = '';
  String type = '';

  String? posterPathSuffix;
  String? backdropPathSuffix;

  // Dates
  String releaseDate = '';
  String firstAirDate = '';
  String lastAirDate = '';
  @override
  String lastUpdated = AppConstants.defaultDate;
  DateTime? createdAt;

  // Numbers
  double voteAverage = 0.0;
  int voteCount = 0;
  double rating = 0.0; // User rating
  DateTime dateRated = DateTime.fromMillisecondsSinceEpoch(0);
  int runtime = 0;
  int numberOfEpisodes = 0;
  int numberOfSeasons = 0;

  Map<String, dynamic>? _externalIdsCache;

  Map<String, dynamic> get externalIds {
    if (_externalIdsCache != null) return _externalIdsCache!;
    if (externalIdsJson == null || externalIdsJson!.isEmpty) return {};
    try {
      _externalIdsCache = jsonDecode(externalIdsJson!);
      return _externalIdsCache!;
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
      return {};
    }
  }

  double popularity = 0.0;
  int budget = 0;
  int revenue = 0;

  // Calculated/Logic fields
  int effectiveRuntime = 0;
  String effectiveReleaseDate = '';
  bool isPinned = false;
  bool notifyNewSeasons = false;

  // Lists (Simple)
  List<int> genreIds = const [];
  List<int> keywordIds = const [];
  List<int> flatrateProviderIds = const [];
  List<String> originCountry = const [];

  // Complex objects stored as JSON strings
  String? creditsJson;
  String? providersJson;
  String? seasonsJson;
  String? recommendationsJson;
  String? nextEpisodeToAirJson;
  String? lastEpisodeToAirJson;
  String? imagesJson;
  String? videosJson;
  String? omdbRatingsJson;
  String? externalIdsJson;
  String? belongsToCollectionJson;

  int lastNotifiedSeason = AppConstants.seasonNotInitialized;

  List<dynamic>? _seasonsCache;

  List<dynamic> get seasons {
    if (_seasonsCache != null) return _seasonsCache!;
    if (seasonsJson == null || seasonsJson!.isEmpty) return const [];
    try {
      final decoded = jsonDecode(seasonsJson!);
      if (decoded is List) {
        _seasonsCache = decoded;
        return _seasonsCache!;
      }
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return const [];
  }

  List<Map<String, dynamic>>? _omdbRatingsCache;

  List<Map<String, dynamic>> get omdbRatings {
    if (_omdbRatingsCache != null) return _omdbRatingsCache!;
    if (omdbRatingsJson == null || omdbRatingsJson!.isEmpty) return const [];
    try {
      final decoded = jsonDecode(omdbRatingsJson!);
      if (decoded is List) {
        _omdbRatingsCache =
            decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        return _omdbRatingsCache!;
      }
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return const [];
  }

  set omdbRatings(List<Map<String, dynamic>> value) {
    omdbRatingsJson = jsonEncode(value);
    _omdbRatingsCache = value;
  }

  void _clearCaches() {
    _externalIdsCache = null;
    _recommendationsCache = null;
    _nextEpisodeToAirCache = null;
    _lastEpisodeToAirCache = null;
    _providersCache = null;
    _creditsMapCache = null;
    _castCache = null;
    _crewCache = null;
    _imagesCache = null;
    _videosCache = null;
    _belongsToCollectionCache = null;
    _seasonsCache = null;
    _omdbRatingsCache = null;
  }

  String character = '';
  String job = '';
  String department = '';

  TmdbTitle({
    required this.tmdbId,
    required this.name,
    this.originalName = '',
    this.originalLanguage = '',
    this.overview = '',
    this.tagline = '',
    this.status = '',
    this.mediaType = '',
    this.imdbId = '',
    this.type = '',
    this.posterPathSuffix,
    this.backdropPathSuffix,
    this.releaseDate = '',
    this.firstAirDate = '',
    this.lastAirDate = '',
    required this.lastUpdated,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.rating = 0.0,
    required this.dateRated,
    this.runtime = 0,
    this.numberOfEpisodes = 0,
    this.numberOfSeasons = 0,
    this.popularity = 0.0,
    this.budget = 0,
    this.revenue = 0,
    this.effectiveRuntime = 0,
    this.effectiveReleaseDate = '',
    this.genreIds = const [],
    this.keywordIds = const [],
    this.flatrateProviderIds = const [],
    this.originCountry = const [],
    this.creditsJson,
    this.providersJson,
    this.seasonsJson,
    this.recommendationsJson,
    this.nextEpisodeToAirJson,
    this.lastEpisodeToAirJson,
    this.imagesJson,
    this.videosJson,
    this.omdbRatingsJson,
    this.externalIdsJson,
    this.belongsToCollectionJson,
    this.homepage = '',
    this.certification = '',
    this.isPinned = false,
    this.notifyNewSeasons = false,
    this.lastNotifiedSeason = AppConstants.seasonNotInitialized,
    this.createdAt,
  }) {
    if (effectiveReleaseDate.isEmpty) {
      effectiveReleaseDate =
          mediaType == ApiConstants.movie ? releaseDate : firstAirDate;
    }
    if (effectiveRuntime == 0) {
      effectiveRuntime =
          mediaType == ApiConstants.movie ? runtime : numberOfEpisodes;
    }
    if (voteAverage.isNaN) voteAverage = 0.0;
    if (rating.isNaN) rating = 0.0;
    if (popularity.isNaN) popularity = 0.0;
  }

  factory TmdbTitle.fromMap({required Map<dynamic, dynamic> title}) {
    return TmdbTitle(
      tmdbId: title[TmdbTitleFields.id] ?? 0,
      name: '',
      lastUpdated: AppConstants.defaultDate,
      dateRated: DateTime.fromMillisecondsSinceEpoch(0),
      isPinned: title[TmdbTitleFields.isPinned] ?? false,
      notifyNewSeasons: title[TmdbTitleFields.notifyNewSeasons] ?? false,
      lastNotifiedSeason: title[TmdbTitleFields.lastNotifiedSeason] ??
          AppConstants.seasonNotInitialized,
      createdAt: title['created_at'] != null
          ? DateTime.tryParse(title['created_at'].toString())
          : null,
    )..fillFromMap(title);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TmdbTitle && tmdbId == other.tmdbId;

  @override
  int get hashCode => tmdbId.hashCode;

  void fillFromMap(Map<dynamic, dynamic> title) {
    _clearCaches();
    if (title['created_at'] != null) {
      createdAt = DateTime.tryParse(title['created_at'].toString());
    }
    if (title[TmdbTitleFields.id] != null) {
      tmdbId = title[TmdbTitleFields.id];
    }

    final mediaTypeVal = title[TmdbTitleFields.mediaType] ?? mediaType;
    mediaType = mediaTypeVal;

    if (title[TmdbTitleFields.name] != null ||
        title[TmdbTitleFields.title] != null) {
      name = title[TmdbTitleFields.name] ?? title[TmdbTitleFields.title] ?? '';
    }

    if (title[TmdbTitleFields.originalName] != null ||
        title[TmdbTitleFields.originalTitle] != null) {
      originalName = title[TmdbTitleFields.originalName] ??
          title[TmdbTitleFields.originalTitle] ??
          '';
    }

    originalLanguage =
        title[TmdbTitleFields.originalLanguage] ?? originalLanguage;
    overview = title[TmdbTitleFields.overview] ?? overview;
    tagline = title[TmdbTitleFields.tagline] ?? tagline;
    status = title[TmdbTitleFields.status] ?? status;
    imdbId = title[TmdbTitleFields.imdbId] ?? imdbId;
    homepage = title[TmdbTitleFields.homepage] ?? homepage;
    certification = title[TmdbTitleFields.certification] ?? certification;
    type = title[TmdbTitleFields.type] ?? type;

    if (title.containsKey(TmdbTitleFields.posterPath)) {
      posterPathSuffix = title[TmdbTitleFields.posterPath];
    }
    if (title.containsKey(TmdbTitleFields.backdropPath)) {
      backdropPathSuffix = title[TmdbTitleFields.backdropPath];
    }

    releaseDate = title[TmdbTitleFields.releaseDate] ?? releaseDate;
    firstAirDate = title[TmdbTitleFields.firstAirDate] ?? firstAirDate;
    lastAirDate = title[TmdbTitleFields.lastAirDate] ?? lastAirDate;
    lastUpdated = title[TmdbTitleFields.lastUpdated] ?? lastUpdated;

    voteAverage =
        (title[TmdbTitleFields.voteAverage] ?? voteAverage).toDouble();
    if (voteAverage.isNaN) voteAverage = 0.0;
    voteCount = title[TmdbTitleFields.voteCount] ?? voteCount;

    if (title[TmdbTitleFields.accountRating] is Map) {
      rating = (title[TmdbTitleFields.accountRating]
                  [TmdbTitleFields.accountRatingValue] ??
              rating)
          .toDouble();
      if (title[TmdbTitleFields.accountRating]
              [TmdbTitleFields.accountRatingDate] !=
          null) {
        dateRated = DateTime.parse(title[TmdbTitleFields.accountRating]
            [TmdbTitleFields.accountRatingDate]);
      }
    } else if (title[TmdbTitleFields.accountRating] is num) {
      rating = title[TmdbTitleFields.accountRating].toDouble();
      if (dateRated.year < 2000) dateRated = DateTime.now();
    } else if (title[TmdbTitleFields.rating] != null) {
      rating = title[TmdbTitleFields.rating].toDouble();
      if (dateRated.year < 2000) dateRated = DateTime.now();
    }
    if (rating.isNaN) rating = 0.0;

    runtime = title[TmdbTitleFields.runtime] ?? runtime;
    numberOfEpisodes =
        title[TmdbTitleFields.numberOfEpisodes] ?? numberOfEpisodes;
    numberOfSeasons = title[TmdbTitleFields.numberOfSeasons] ?? numberOfSeasons;
    popularity = (title[TmdbTitleFields.popularity] ?? popularity).toDouble();
    if (popularity.isNaN) popularity = 0.0;
    budget = title[TmdbTitleFields.budget] ?? budget;
    revenue = title[TmdbTitleFields.revenue] ?? revenue;
    isPinned = title[TmdbTitleFields.isPinned] ?? isPinned;
    notifyNewSeasons =
        title[TmdbTitleFields.notifyNewSeasons] ?? notifyNewSeasons;
    lastNotifiedSeason =
        title[TmdbTitleFields.lastNotifiedSeason] ?? lastNotifiedSeason;

    effectiveReleaseDate =
        mediaType == ApiConstants.movie ? releaseDate : firstAirDate;
    effectiveRuntime =
        mediaType == ApiConstants.movie ? runtime : numberOfEpisodes;

    if (title[TmdbTitleFields.originCountry] is List) {
      originCountry = List<String>.from(title[TmdbTitleFields.originCountry]);
    }
    if (originCountry.isEmpty &&
        title[TmdbTitleFields.productionCountries] is List) {
      originCountry = (title[TmdbTitleFields.productionCountries] as List)
          .whereType<Map>()
          .map((c) => c[AppConstants.iso3166_1] as String?)
          .whereType<String>()
          .toList();
    }

    if (title[TmdbTitleFields.credits] != null ||
        title[TmdbTitleFields.aggregateCredits] != null) {
      creditsJson = jsonEncode(title[TmdbTitleFields.credits] ??
          title[TmdbTitleFields.aggregateCredits]);
    }
    if (title[TmdbTitleFields.providers] != null) {
      providersJson = jsonEncode(title[TmdbTitleFields.providers]);
      TmdbTitle.updateProviderIds(
          this, Map<String, dynamic>.from(title[TmdbTitleFields.providers]));
    }
    if (title[TmdbTitleFields.seasons] != null) {
      seasonsJson = jsonEncode(title[TmdbTitleFields.seasons]);
    }
    if (title[TmdbTitleFields.recommendations] != null) {
      recommendationsJson = jsonEncode(title[TmdbTitleFields.recommendations]);
    }
    if (title.containsKey(TmdbTitleFields.nextEpisodeToAir)) {
      nextEpisodeToAirJson = title[TmdbTitleFields.nextEpisodeToAir] != null
          ? jsonEncode(title[TmdbTitleFields.nextEpisodeToAir])
          : null;
    }
    if (title.containsKey(TmdbTitleFields.lastEpisodeToAir)) {
      lastEpisodeToAirJson = title[TmdbTitleFields.lastEpisodeToAir] != null
          ? jsonEncode(title[TmdbTitleFields.lastEpisodeToAir])
          : null;
    }
    if (title[TmdbTitleFields.images] != null) {
      imagesJson = jsonEncode(title[TmdbTitleFields.images]);
    }
    if (title[TmdbTitleFields.videos] != null) {
      videosJson = jsonEncode(title[TmdbTitleFields.videos]);
    }
    if (title[TmdbTitleFields.omdbRatings] != null) {
      omdbRatingsJson = jsonEncode(title[TmdbTitleFields.omdbRatings]);
    }
    if (title.containsKey(TmdbTitleFields.externalIds)) {
      externalIdsJson = title[TmdbTitleFields.externalIds] != null
          ? jsonEncode(title[TmdbTitleFields.externalIds])
          : null;
    }
    if (title.containsKey(TmdbTitleFields.belongsToCollection)) {
      belongsToCollectionJson =
          title[TmdbTitleFields.belongsToCollection] != null
              ? jsonEncode(title[TmdbTitleFields.belongsToCollection])
              : null;
    }

    character = title[TmdbTitleFields.character] ?? character;
    job = title[TmdbTitleFields.job] ?? job;
    department = title[TmdbTitleFields.department] ?? department;

    updateGenreIds(
        this, title[TmdbTitleFields.genres], title[TmdbTitleFields.genreIds]);

    if (title[TmdbTitleFields.keywordIds] is List) {
      keywordIds = List<int>.from(title[TmdbTitleFields.keywordIds]);
    }

    updateProviderIds(this, title[TmdbTitleFields.providers]);
  }

  Map<String, dynamic> toMap() {
    return {
      TmdbTitleFields.id: tmdbId,
      TmdbTitleFields.name: name,
      TmdbTitleFields.title: name,
      TmdbTitleFields.originalName: originalName,
      TmdbTitleFields.originalTitle: originalName,
      TmdbTitleFields.originalLanguage: originalLanguage,
      TmdbTitleFields.overview: overview,
      TmdbTitleFields.tagline: tagline,
      TmdbTitleFields.status: status,
      TmdbTitleFields.mediaType: mediaType,
      TmdbTitleFields.imdbId: imdbId,
      TmdbTitleFields.homepage: homepage,
      TmdbTitleFields.certification: certification,
      TmdbTitleFields.type: type,
      TmdbTitleFields.posterPath: posterPathSuffix,
      TmdbTitleFields.backdropPath: backdropPathSuffix,
      TmdbTitleFields.releaseDate: releaseDate,
      TmdbTitleFields.firstAirDate: firstAirDate,
      TmdbTitleFields.lastAirDate: lastAirDate,
      TmdbTitleFields.lastUpdated: lastUpdated,
      TmdbTitleFields.voteAverage: voteAverage,
      TmdbTitleFields.voteCount: voteCount,
      TmdbTitleFields.accountRating: {
        TmdbTitleFields.accountRatingValue: rating,
        TmdbTitleFields.accountRatingDate: dateRated.toIso8601String(),
      },
      TmdbTitleFields.runtime: runtime,
      TmdbTitleFields.numberOfEpisodes: numberOfEpisodes,
      TmdbTitleFields.numberOfSeasons: numberOfSeasons,
      TmdbTitleFields.popularity: popularity,
      TmdbTitleFields.budget: budget,
      TmdbTitleFields.revenue: revenue,
      TmdbTitleFields.isPinned: isPinned,
      TmdbTitleFields.notifyNewSeasons: notifyNewSeasons,
      TmdbTitleFields.lastNotifiedSeason: lastNotifiedSeason,
      TmdbTitleFields.genreIds: genreIds,
      TmdbTitleFields.keywordIds: keywordIds,
      TmdbTitleFields.flatrateProviderIds: flatrateProviderIds,
      TmdbTitleFields.originCountry: originCountry,
      TmdbTitleFields.belongsToCollection: belongsToCollection,
      TmdbTitleFields.externalIds: externalIds.isNotEmpty ? externalIds : null,
      TmdbTitleFields.credits: creditsJson != null
          ? (_creditsMapCache ??= jsonDecode(creditsJson!))
          : null,
      TmdbTitleFields.providers:
          providersJson != null ? jsonDecode(providersJson!) : null,
      TmdbTitleFields.seasons: seasons.isNotEmpty ? seasons : null,
      TmdbTitleFields.recommendations:
          recommendationsJson != null ? jsonDecode(recommendationsJson!) : null,
      TmdbTitleFields.nextEpisodeToAir: nextEpisodeToAirJson != null
          ? jsonDecode(nextEpisodeToAirJson!)
          : null,
      TmdbTitleFields.lastEpisodeToAir: lastEpisodeToAirJson != null
          ? jsonDecode(lastEpisodeToAirJson!)
          : null,
      TmdbTitleFields.images:
          imagesJson != null ? jsonDecode(imagesJson!) : null,
      TmdbTitleFields.videos:
          videosJson != null ? jsonDecode(videosJson!) : null,
      TmdbTitleFields.omdbRatings: omdbRatings.isNotEmpty ? omdbRatings : null,
      TmdbTitleFields.character: character,
      TmdbTitleFields.job: job,
      TmdbTitleFields.department: department,
    };
  }

  bool get isMovie => name.isEmpty
      ? (mediaType == ApiConstants.movie)
      : (mediaType == ApiConstants.movie ||
          (mediaType.isEmpty && name.isNotEmpty && originalName.isNotEmpty));

  bool get isSerie => mediaType == ApiConstants.tv;

  bool get isSeenOnly => rating == AppConstants.seenRating;
  bool get isRated => rating > AppConstants.seenRating;
  bool get hasRating => rating > 0.0;

  bool get isOnAir =>
      status == TitleStatus.returning ||
      status == TitleStatus.inProduction ||
      status == TitleStatus.planned;

  bool get isMiniSerie => type == TvShowType.miniseries;

  String get posterPath =>
      posterPathSuffix != null && posterPathSuffix!.isNotEmpty
          ? UrlConstants.tmdbImageOriginalTemplate
              .replaceFirst('{PATH}', posterPathSuffix!)
          : '';

  String get backdropPath =>
      backdropPathSuffix != null && backdropPathSuffix!.isNotEmpty
          ? UrlConstants.tmdbImageOriginalTemplate
              .replaceFirst('{PATH}', backdropPathSuffix!)
          : '';

  List<TmdbGenre> get genres => TmdbGenreService().getGenresFromIds(genreIds);

  void updateRating(double value) {
    rating = value;
    dateRated = DateTime.now();
  }

  List<TmdbTitle>? _recommendationsCache;

  List<TmdbTitle> get recommendations {
    if (_recommendationsCache != null) return _recommendationsCache!;
    if (recommendationsJson == null) return [];
    try {
      final decoded = jsonDecode(recommendationsJson!);
      if (decoded is List) {
        _recommendationsCache = decoded
            .map((e) => TmdbTitle.fromMap(title: e as Map<String, dynamic>))
            .toList();
        return _recommendationsCache!;
      }
      return [];
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
      return [];
    }
  }

  TmdbEpisode? _nextEpisodeToAirCache;

  TmdbEpisode? get nextEpisodeToAir {
    if (_nextEpisodeToAirCache != null) return _nextEpisodeToAirCache;
    if (nextEpisodeToAirJson == null) return null;
    try {
      final map = jsonDecode(nextEpisodeToAirJson!) as Map<String, dynamic>;
      _nextEpisodeToAirCache = TmdbEpisode.fromMap(map, tvId: tmdbId);
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return _nextEpisodeToAirCache;
  }

  TmdbEpisode? _lastEpisodeToAirCache;

  TmdbEpisode? get lastEpisodeToAir {
    if (_lastEpisodeToAirCache != null) return _lastEpisodeToAirCache;
    if (lastEpisodeToAirJson == null) return null;
    try {
      final map = jsonDecode(lastEpisodeToAirJson!) as Map<String, dynamic>;
      _lastEpisodeToAirCache = TmdbEpisode.fromMap(map, tvId: tmdbId);
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return _lastEpisodeToAirCache;
  }

  String get nextEpisodeAirDate {
    return nextEpisodeToAir?.airDate ?? '';
  }

  String get lastEpisodeAirDate {
    return lastEpisodeToAir?.airDate ?? '';
  }

  TmdbProviders? _providersCache;

  TmdbProviders get providers {
    if (_providersCache != null) return _providersCache!;
    if (providersJson == null) return TmdbProviders(providers: {});
    try {
      _providersCache = TmdbProviders(providers: jsonDecode(providersJson!));
      return _providersCache!;
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
      return TmdbProviders(providers: {});
    }
  }

  Map<String, dynamic>? _creditsMapCache;

  List<TmdbPerson>? _castCache;

  List<TmdbPerson> get cast {
    if (_castCache != null) return _castCache!;
    if (creditsJson == null) return [];
    try {
      _creditsMapCache ??= jsonDecode(creditsJson!);
      _castCache = TmdbPerson.parsePersonList(
          _creditsMapCache![PersonAttributes.cast] is List
              ? _creditsMapCache![PersonAttributes.cast]
              : null,
          PersonAttributes.cast);
      return _castCache!;
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
      return [];
    }
  }

  List<TmdbPerson>? _crewCache;

  List<TmdbPerson> get crew {
    if (_crewCache != null) return _crewCache!;
    if (creditsJson == null) return [];
    try {
      _creditsMapCache ??= jsonDecode(creditsJson!);
      _crewCache = TmdbPerson.parsePersonList(
          _creditsMapCache![PersonAttributes.crew] is List
              ? _creditsMapCache![PersonAttributes.crew]
              : null,
          PersonAttributes.crew);
      return _crewCache!;
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
      return [];
    }
  }

  String get duration {
    String duration = '';

    if (effectiveRuntime > 0) {
      if (mediaType == ApiConstants.movie) {
        int hours = (effectiveRuntime / 60).floor().toInt();
        int minutes = effectiveRuntime - hours * 60;
        if (hours > 0) duration = '${hours}h ';
        duration += '${minutes}m';
      } else {
        duration = '${effectiveRuntime}eps';
      }
    }
    return duration;
  }

  String get titleLink {
    if (mediaType == ApiConstants.movie) {
      return UrlConstants.tmdbMovieWebTemplate
          .replaceFirst('{ID}', tmdbId.toString());
    } else {
      return UrlConstants.tmdbTvWebTemplate
          .replaceFirst('{ID}', tmdbId.toString());
    }
  }

  List<String>? _imagesCache;

  List<String> get images {
    if (_imagesCache != null) return _imagesCache!;
    if (imagesJson == null) return [];
    try {
      final decoded = jsonDecode(imagesJson!);
      if (decoded is List) {
        _imagesCache = decoded.map((e) => e.toString()).toList();
        return _imagesCache!;
      }
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return [];
  }

  List<Map<String, dynamic>>? _videosCache;

  List<Map<String, dynamic>> get videos {
    if (_videosCache != null) return _videosCache!;
    if (videosJson == null) return [];
    try {
      final decoded = jsonDecode(videosJson!);
      if (decoded is List) {
        _videosCache = decoded.map((e) => e as Map<String, dynamic>).toList();
        return _videosCache!;
      }
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return [];
  }

  set videos(List<Map<String, dynamic>> value) {
    videosJson = jsonEncode(value);
  }

  static void updateGenreIds(
      TmdbTitle title, dynamic genres, dynamic genreIdsList) {
    final ids = <int>[];
    if (genreIdsList is List) {
      ids.addAll(List<int>.from(genreIdsList));
    } else if (genres is List) {
      for (var genre in genres) {
        if (genre is Map && genre[TmdbTitleFields.id] != null) {
          ids.add(genre[TmdbTitleFields.id]);
        }
      }
    }
    if (ids.isNotEmpty) {
      title.genreIds = ids;
    }
  }

  Map<String, dynamic>? _belongsToCollectionCache;

  Map<String, dynamic>? get belongsToCollection {
    if (_belongsToCollectionCache != null) return _belongsToCollectionCache;
    if (belongsToCollectionJson == null) return null;
    try {
      _belongsToCollectionCache = jsonDecode(belongsToCollectionJson!);
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
    return _belongsToCollectionCache;
  }

  static void updateProviderIds(TmdbTitle title, dynamic providers) {
    if (providers is Map) {
      final provs = TmdbProviders(providers: providers);
      title.flatrateProviderIds = {
        ...provs.flatrate.map((p) => p.id),
        ...provs.free.map((p) => p.id),
        ...provs.ads.map((p) => p.id),
      }.toList();
    }
  }
}
