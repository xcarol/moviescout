import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart';
import 'package:moviescout/core/database/app_database.dart';
import 'package:moviescout/core/database/drift_mappers.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/seasons/models/tmdb_season.dart';
import 'package:moviescout/features/seasons/models/tmdb_episode.dart';
import 'package:moviescout/features/watchlist/models/user_list_entry.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/core/services/local_database_service.dart';
import 'package:moviescout/features/titles/services/tmdb_base_list_service.dart'
    show RatingFilter;
import 'package:moviescout/core/utils/api_constants.dart';
import 'package:moviescout/core/utils/app_constants.dart';
import 'package:moviescout/core/utils/text_normalizer.dart';
import 'package:moviescout/core/services/error_service.dart';

class LocalTitleRepository {
  static LocalTitleRepository? _instance;
  final AppDatabase _db;

  factory LocalTitleRepository({AppDatabase? db}) {
    if (db != null) {
      return LocalTitleRepository._internal(db: db);
    }
    return _instance ??= LocalTitleRepository._internal();
  }

  LocalTitleRepository._internal({AppDatabase? db})
      : _db = db ?? LocalDatabaseService.instance;

  static LocalTitleRepository get instance =>
      _instance ??= LocalTitleRepository._internal();

  @visibleForTesting
  static void setMockInstance(LocalTitleRepository mock) {
    _instance = mock;
  }

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  Future<T> _retryOnLocked<T>(Future<T> Function() action,
      {int maxAttempts = 4}) async {
    int attempts = 0;
    while (true) {
      try {
        return await action();
      } catch (e, stackTrace) {
        attempts++;
        final isLocked = e.toString().contains('database is locked') ||
            (e is SqliteException &&
                (e.resultCode == 5 ||
                    e.extendedResultCode == 261 ||
                    e.extendedResultCode == 517));
        if (isLocked && attempts < maxAttempts) {
          await Future.delayed(Duration(milliseconds: 250 * attempts));
          continue;
        }
        if (isLocked) {
          ErrorService.log(
            e,
            stackTrace: stackTrace,
            userMessage: 'Database locked after $attempts attempts',
          );
        }
        rethrow;
      }
    }
  }

  void _mergeTitleMetadata(TmdbTitle newTitle, TmdbTitle currentTitle,
      {String? listName}) {
    if (listName != AppConstants.watchlist) {
      newTitle.isPinned = currentTitle.isPinned;
    }

    if (listName != AppConstants.rateslist) {
      newTitle.notifyNewSeasons = currentTitle.notifyNewSeasons;
    }

    newTitle.lastNotifiedSeason = math.max(
      newTitle.lastNotifiedSeason,
      currentTitle.lastNotifiedSeason,
    );

    if (newTitle.rating == 0.0 && currentTitle.rating > 0.0) {
      newTitle.rating = currentTitle.rating;
      newTitle.dateRated = currentTitle.dateRated;
    }

    newTitle.omdbRatingsJson ??= currentTitle.omdbRatingsJson;
  }

  Future<void> saveTitles(List<TmdbTitle> titles, String listName) async {
    if (titles.isEmpty) return;

    final now = DateTime.now().toUtc();
    await _retryOnLocked(() async {
      await _db.transaction(() async {
        for (var j = 0; j < titles.length; j++) {
          final title = titles[j];
          final id = '${title.tmdbId}_${title.mediaType}';
          final existing = await (_db.select(_db.tmdbTitles)
                ..where((t) => t.id.equals(id)))
              .getSingleOrNull();

          if (existing != null) {
            _mergeTitleMetadata(title, DriftMapper.toDomainTitle(existing),
                listName: listName);
          }

          await _db
              .into(_db.tmdbTitles)
              .insertOnConflictUpdate(DriftMapper.toCompanionTitle(title));

          final entryId = '${listName}_${title.tmdbId}_${title.mediaType}';
          final existingEntry = await (_db.select(_db.userListEntries)
                ..where((e) => e.id.equals(entryId)))
              .getSingleOrNull();

          final entryCreatedAt = title.createdAt ??
              existingEntry?.createdAt ??
              now.add(Duration(seconds: j));

          await _db.into(_db.userListEntries).insertOnConflictUpdate(
                UserListEntriesCompanion(
                  id: Value(entryId),
                  listName: Value(listName),
                  tmdbId: Value(title.tmdbId),
                  mediaType: Value(title.mediaType),
                  createdAt: Value(entryCreatedAt),
                ),
              );
        }
      });
    });
  }

  Future<void> updateTitlesMetadata(List<TmdbTitle> titles) async {
    if (titles.isEmpty) return;

    await _retryOnLocked(() async {
      await _db.transaction(() async {
        for (final title in titles) {
          final id = '${title.tmdbId}_${title.mediaType}';
          final existing = await (_db.select(_db.tmdbTitles)
                ..where((t) => t.id.equals(id)))
              .getSingleOrNull();

          if (existing != null) {
            _mergeTitleMetadata(title, DriftMapper.toDomainTitle(existing));
          }

          await _db
              .into(_db.tmdbTitles)
              .insertOnConflictUpdate(DriftMapper.toCompanionTitle(title));
        }
      });
    });
  }

  Future<void> updateIsPinnedList(List<TmdbTitle> titles) async {
    await _retryOnLocked(() async {
      await _db.batch((batch) {
        for (final title in titles) {
          final id = '${title.tmdbId}_${title.mediaType}';
          batch.update(
            _db.tmdbTitles,
            TmdbTitlesCompanion(isPinned: Value(title.isPinned)),
            where: (t) => t.id.equals(id),
          );
        }
      });
    });
  }

  Future<void> updateRatingList(List<TmdbTitle> titles) async {
    await _retryOnLocked(() async {
      await _db.batch((batch) {
        for (final title in titles) {
          final id = '${title.tmdbId}_${title.mediaType}';
          batch.update(
            _db.tmdbTitles,
            TmdbTitlesCompanion(
              rating: Value(title.rating),
              dateRated: Value(title.dateRated),
            ),
            where: (t) => t.id.equals(id),
          );
        }
      });
    });
  }

  Future<void> updateNotifyNewSeasonsList(List<TmdbTitle> titles) async {
    await _retryOnLocked(() async {
      await _db.batch((batch) {
        for (final title in titles) {
          final id = '${title.tmdbId}_${title.mediaType}';
          batch.update(
            _db.tmdbTitles,
            TmdbTitlesCompanion(
              notifyNewSeasons: Value(title.notifyNewSeasons),
              lastNotifiedSeason: Value(title.lastNotifiedSeason),
            ),
            where: (t) => t.id.equals(id),
          );
        }
      });
    });
  }

  Future<void> invalidateSeasonsAndEpisodes(int tvId) async {
    final epochDateStr =
        DateTime.fromMillisecondsSinceEpoch(0).toIso8601String();
    await _retryOnLocked(() async {
      await _db.transaction(() async {
        await (_db.update(_db.tmdbSeasons)..where((s) => s.tvId.equals(tvId)))
            .write(TmdbSeasonsCompanion(lastUpdated: Value(epochDateStr)));
        await (_db.update(_db.tmdbEpisodes)..where((e) => e.tvId.equals(tvId)))
            .write(TmdbEpisodesCompanion(lastUpdated: Value(epochDateStr)));
      });
    });
  }

  Future<void> deleteTitles(
      String listName, List<int> tmdbIds, List<String> mediaTypes) async {
    if (tmdbIds.isEmpty) return;

    await _retryOnLocked(() async {
      await _db.transaction(() async {
        for (var i = 0; i < tmdbIds.length; i++) {
          final id = tmdbIds[i];
          final type = mediaTypes[i];

          await (_db.delete(_db.userListEntries)
                ..where((e) =>
                    e.listName.equals(listName) &
                    e.tmdbId.equals(id) &
                    e.mediaType.equals(type)))
              .go();

          final remainingEntries = await (_db.select(_db.userListEntries)
                ..where((e) => e.tmdbId.equals(id) & e.mediaType.equals(type)))
              .get();

          final titleId = '${id}_$type';
          if (remainingEntries.isEmpty) {
            await (_db.delete(_db.tmdbTitles)
                  ..where((t) => t.id.equals(titleId)))
                .go();
            await (_db.delete(_db.titleComments)
                  ..where(
                      (c) => c.tmdbId.equals(id) & c.mediaType.equals(type)))
                .go();
            if (type == ApiConstants.tv || type == AppConstants.miniseries) {
              await (_db.delete(_db.tmdbSeasons)
                    ..where((s) => s.tvId.equals(id)))
                  .go();
              await (_db.delete(_db.tmdbEpisodes)
                    ..where((e) => e.tvId.equals(id)))
                  .go();
            }
          }
        }
      });
    });
  }

  Future<void> clearList(String listName) async {
    await _retryOnLocked(() async {
      await _db.transaction(() async {
        final entries = await (_db.select(_db.userListEntries)
              ..where((e) => e.listName.equals(listName)))
            .get();

        await (_db.delete(_db.userListEntries)
              ..where((e) => e.listName.equals(listName)))
            .go();

        for (final entry in entries) {
          final remaining = await (_db.select(_db.userListEntries)
                ..where((e) =>
                    e.tmdbId.equals(entry.tmdbId) &
                    e.mediaType.equals(entry.mediaType)))
              .get();

          final titleId = '${entry.tmdbId}_${entry.mediaType}';
          if (remaining.isEmpty) {
            await (_db.delete(_db.tmdbTitles)
                  ..where((t) => t.id.equals(titleId)))
                .go();
            if (entry.mediaType == ApiConstants.tv ||
                entry.mediaType == AppConstants.miniseries) {
              await (_db.delete(_db.tmdbSeasons)
                    ..where((s) => s.tvId.equals(entry.tmdbId)))
                  .go();
              await (_db.delete(_db.tmdbEpisodes)
                    ..where((e) => e.tvId.equals(entry.tmdbId)))
                  .go();
            }
          }
        }
      });
    });
  }

  Future<bool> hasRatedTitles(String listName) async {
    final query = _db.select(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ])
      ..where(_db.userListEntries.listName.equals(listName))
      ..where(_db.tmdbTitles.rating.isBiggerThanValue(AppConstants.seenRating))
      ..limit(1);

    final result = await query.get();
    return result.isNotEmpty;
  }

  Future<bool> hasTitlesInList(List<int> tmdbIds, String listName) async {
    if (tmdbIds.isEmpty) return false;
    final query = _db.select(_db.userListEntries)
      ..where((e) => e.listName.equals(listName) & e.tmdbId.isIn(tmdbIds))
      ..limit(1);
    final result = await query.get();
    return result.isNotEmpty;
  }

  Future<List<TmdbTitle>> getUninitializedTitles() async {
    final query = _db.select(_db.tmdbTitles)
      ..where((t) => t.lastUpdated.equals(AppConstants.defaultDate));
    final results = await query.get();
    return results.map(DriftMapper.toDomainTitle).toList();
  }

  Future<void> markAllTitlesUninitialized() async {
    await _db.update(_db.tmdbTitles).write(
          const TmdbTitlesCompanion(
            lastUpdated: Value(AppConstants.defaultDate),
          ),
        );
  }

  Future<int> countTitles(String listName) async {
    final countExp = _db.userListEntries.id.count();
    final query = _db.selectOnly(_db.userListEntries)
      ..addColumns([countExp])
      ..where(_db.userListEntries.listName.equals(listName));
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<TmdbTitle?> getTitleByTmdbId(
      String listName, int tmdbId, String mediaType) async {
    final query = _db.select(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ])
      ..where(_db.userListEntries.listName.equals(listName))
      ..where(_db.tmdbTitles.tmdbId.equals(tmdbId))
      ..where(_db.tmdbTitles.mediaType.equals(mediaType))
      ..limit(1);

    final row = await query.getSingleOrNull();
    return row != null
        ? DriftMapper.toDomainTitle(row.readTable(_db.tmdbTitles))
        : null;
  }

  Future<TmdbSeason?> getSeason(int tvId, int seasonNumber) async {
    final query = _db.select(_db.tmdbSeasons)
      ..where((s) => s.tvId.equals(tvId) & s.seasonNumber.equals(seasonNumber))
      ..limit(1);
    final result = await query.getSingleOrNull();
    return result != null ? DriftMapper.toDomainSeason(result) : null;
  }

  Future<void> putSeason(TmdbSeason season) async {
    await _db
        .into(_db.tmdbSeasons)
        .insertOnConflictUpdate(DriftMapper.toCompanionSeason(season));
  }

  Future<TmdbEpisode?> getEpisode(
      int tvId, int seasonNumber, int episodeNumber) async {
    final query = _db.select(_db.tmdbEpisodes)
      ..where((e) =>
          e.tvId.equals(tvId) &
          e.seasonNumber.equals(seasonNumber) &
          e.episodeNumber.equals(episodeNumber))
      ..limit(1);
    final result = await query.getSingleOrNull();
    return result != null ? DriftMapper.toDomainEpisode(result) : null;
  }

  Future<void> putEpisode(TmdbEpisode episode) async {
    await _db
        .into(_db.tmdbEpisodes)
        .insertOnConflictUpdate(DriftMapper.toCompanionEpisode(episode));
  }

  Future<List<TmdbEpisode>> getRatedEpisodes() async {
    final query = _db.select(_db.tmdbEpisodes)
      ..where((e) => e.rating.isBiggerThanValue(0.0));
    final results = await query.get();
    return results.map(DriftMapper.toDomainEpisode).toList();
  }

  Future<TmdbTitle?> getTitleGlobal(int tmdbId, String mediaType) async {
    final query = _db.select(_db.tmdbTitles)
      ..where((t) => t.tmdbId.equals(tmdbId) & t.mediaType.equals(mediaType))
      ..limit(1);
    final result = await query.getSingleOrNull();
    return result != null ? DriftMapper.toDomainTitle(result) : null;
  }

  Future<List<TmdbTitle>> getTitlesByTmdbIds(List<int> tmdbIds) async {
    if (tmdbIds.isEmpty) return [];
    final query = _db.select(_db.tmdbTitles)
      ..where((t) => t.tmdbId.isIn(tmdbIds));
    final results = await query.get();
    return results.map(DriftMapper.toDomainTitle).toList();
  }

  Future<List<int>> getAllTmdbIds(String listName) async {
    final query = _db.select(_db.userListEntries)
      ..where((e) => e.listName.equals(listName));
    final results = await query.get();
    return results.map((e) => e.tmdbId).toList();
  }

  Future<List<UserListEntry>> getAllEntries(String listName) async {
    final query = _db.select(_db.userListEntries)
      ..where((e) => e.listName.equals(listName))
      ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]);
    final results = await query.get();
    return results.map(DriftMapper.toDomainUserListEntry).toList();
  }

  Future<List<List<int>>> getAllGenreIds(String listName) async {
    final query = _db.select(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ])
      ..where(_db.userListEntries.listName.equals(listName));

    final results = await query.get();
    return results
        .map((row) => row.readTable(_db.tmdbTitles).genreIds.toList())
        .toList();
  }

  Future<List<TmdbTitle>> getAllTitlesInList(String listName) async {
    final query = _db.select(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ])
      ..where(_db.userListEntries.listName.equals(listName));

    final results = await query.get();
    return results
        .map((row) => DriftMapper.toDomainTitle(row.readTable(_db.tmdbTitles)))
        .toList();
  }

  Future<List<TmdbTitle>> getAllTitles() async {
    final results = await _db.select(_db.tmdbTitles).get();
    return results.map(DriftMapper.toDomainTitle).toList();
  }

  bool _matchesNormalizedText(
    String normalizedQuery, {
    required String name,
    required String originalName,
    required String overview,
    required String tagline,
  }) {
    return normalizeForSearch(name).contains(normalizedQuery) ||
        normalizeForSearch(originalName).contains(normalizedQuery) ||
        normalizeForSearch(overview).contains(normalizedQuery) ||
        normalizeForSearch(tagline).contains(normalizedQuery);
  }

  void _applyFilters({
    required dynamic query,
    required String listName,
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
  }) {
    query.where(_db.userListEntries.listName.equals(listName));

    if (pinned != null) {
      query.where(_db.tmdbTitles.isPinned.equals(pinned));
    }

    if (filterGenres.isNotEmpty) {
      if (filterExcludeGenres) {
        for (final genre in filterGenres) {
          query.where(CustomExpression<bool>(
              'NOT EXISTS (SELECT 1 FROM json_each(tmdb_titles.genre_ids) WHERE value = $genre)'));
        }
      } else {
        final genresList = filterGenres.join(',');
        query.where(CustomExpression<bool>(
            'EXISTS (SELECT 1 FROM json_each(tmdb_titles.genre_ids) WHERE value IN ($genresList))'));
      }
    }

    if (filterMediaType.isNotEmpty) {
      if (filterMediaType == AppConstants.miniseries) {
        query.where(_db.tmdbTitles.mediaType.equals(ApiConstants.tv) &
            _db.tmdbTitles.type.equals(TvShowType.miniseries));
      } else {
        query.where(_db.tmdbTitles.mediaType.equals(filterMediaType));
      }
    }

    if (filterByProviders) {
      if (filterProvidersIds.isNotEmpty) {
        final providersList = filterProvidersIds.join(',');
        query.where(CustomExpression<bool>(
            'EXISTS (SELECT 1 FROM json_each(tmdb_titles.flatrate_provider_ids) WHERE value IN ($providersList))'));
      } else {
        query.where(const CustomExpression<bool>('0 = 1'));
      }
    }

    if (filterRating == RatingFilter.rated) {
      query.where(
          _db.tmdbTitles.rating.isBiggerThanValue(AppConstants.seenRating));
    } else if (filterRating == RatingFilter.seenOnly) {
      query.where(_db.tmdbTitles.rating.equals(AppConstants.seenRating));
    } else if (filterRating == RatingFilter.followingOnly) {
      query.where(_db.tmdbTitles.notifyNewSeasons.equals(true));
    }
  }

  List<OrderingTerm> _buildOrderTerms(String sortOption, bool sortAscending) {
    if (sortOption == SortOption.addedOrder) {
      return [
        OrderingTerm(
          expression: _db.userListEntries.createdAt,
          mode: sortAscending ? OrderingMode.asc : OrderingMode.desc,
        ),
      ];
    }
    if (sortOption == SortOption.runtime) {
      return [
        OrderingTerm.asc(_db.tmdbTitles.mediaType),
        OrderingTerm(
          expression: _db.tmdbTitles.effectiveRuntime,
          mode: sortAscending ? OrderingMode.asc : OrderingMode.desc,
        ),
      ];
    }
    Expression sortField = _db.tmdbTitles.name;
    switch (sortOption) {
      case SortOption.rating:
        sortField = _db.tmdbTitles.voteAverage;
        break;
      case SortOption.userRating:
        sortField = _db.tmdbTitles.rating;
        break;
      case SortOption.dateRated:
        sortField = _db.tmdbTitles.dateRated;
        break;
      case SortOption.releaseDate:
        sortField = _db.tmdbTitles.effectiveReleaseDate;
        break;
      case SortOption.alphabetically:
      default:
        sortField = _db.tmdbTitles.name;
        break;
    }
    return [
      OrderingTerm(
        expression: sortField,
        mode: sortAscending ? OrderingMode.asc : OrderingMode.desc,
      ),
    ];
  }

  Future<List<String>> _getMatchingTitleIds({
    required String listName,
    required String normalizedQuery,
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    String sortOption = SortOption.alphabetically,
    bool sortAscending = true,
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
    bool includeOrdering = true,
  }) async {
    final query = _db.selectOnly(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ])
      ..addColumns([
        _db.tmdbTitles.id,
        _db.tmdbTitles.name,
        _db.tmdbTitles.originalName,
        _db.tmdbTitles.overview,
        _db.tmdbTitles.tagline,
      ]);

    _applyFilters(
      query: query,
      listName: listName,
      filterMediaType: filterMediaType,
      filterGenres: filterGenres,
      filterExcludeGenres: filterExcludeGenres,
      filterByProviders: filterByProviders,
      filterProvidersIds: filterProvidersIds,
      filterRating: filterRating,
      pinned: pinned,
    );

    if (includeOrdering) {
      query.orderBy(_buildOrderTerms(sortOption, sortAscending));
    }

    final rows = await query.get();
    final matchingIds = <String>[];
    for (final row in rows) {
      final id = row.read(_db.tmdbTitles.id);
      if (id == null) continue;
      if (_matchesNormalizedText(
        normalizedQuery,
        name: row.read(_db.tmdbTitles.name) ?? '',
        originalName: row.read(_db.tmdbTitles.originalName) ?? '',
        overview: row.read(_db.tmdbTitles.overview) ?? '',
        tagline: row.read(_db.tmdbTitles.tagline) ?? '',
      )) {
        matchingIds.add(id);
      }
    }
    return matchingIds;
  }

  JoinedSelectStatement _buildJoinedQuery({
    required String listName,
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    String sortOption = SortOption.alphabetically,
    bool sortAscending = true,
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
  }) {
    final query = _db.select(_db.tmdbTitles).join([
      innerJoin(
        _db.userListEntries,
        _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
            _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
      ),
    ]);

    _applyFilters(
      query: query,
      listName: listName,
      filterMediaType: filterMediaType,
      filterGenres: filterGenres,
      filterExcludeGenres: filterExcludeGenres,
      filterByProviders: filterByProviders,
      filterProvidersIds: filterProvidersIds,
      filterRating: filterRating,
      pinned: pinned,
    );

    query.orderBy(_buildOrderTerms(sortOption, sortAscending));

    return query;
  }

  Future<List<TmdbTitle>> getTitles({
    required String listName,
    String filterText = '',
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    String sortOption = SortOption.alphabetically,
    bool sortAscending = true,
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
    int offset = 0,
    int limit = 10,
  }) async {
    return _retryOnLocked(() async {
      final normalizedQuery = normalizeForSearch(filterText.trim());
      if (normalizedQuery.isNotEmpty) {
        final matchingIds = await _getMatchingTitleIds(
          listName: listName,
          normalizedQuery: normalizedQuery,
          filterMediaType: filterMediaType,
          filterGenres: filterGenres,
          filterExcludeGenres: filterExcludeGenres,
          filterByProviders: filterByProviders,
          filterProvidersIds: filterProvidersIds,
          sortOption: sortOption,
          sortAscending: sortAscending,
          filterRating: filterRating,
          pinned: pinned,
        );

        if (offset >= matchingIds.length || limit <= 0) return [];
        final end = math.min(offset + limit, matchingIds.length);
        final pageIds = matchingIds.sublist(offset, end);

        final rows = await (_db.select(_db.tmdbTitles)
              ..where((t) => t.id.isIn(pageIds)))
            .get();
        final byId = {
          for (final row in rows) row.id: DriftMapper.toDomainTitle(row),
        };
        return [
          for (final id in pageIds)
            if (byId[id] != null) byId[id]!,
        ];
      }

      final query = _buildJoinedQuery(
        listName: listName,
        filterMediaType: filterMediaType,
        filterGenres: filterGenres,
        filterExcludeGenres: filterExcludeGenres,
        filterByProviders: filterByProviders,
        filterProvidersIds: filterProvidersIds,
        sortOption: sortOption,
        sortAscending: sortAscending,
        filterRating: filterRating,
        pinned: pinned,
      );

      query.limit(limit, offset: offset);
      final rows = await query.get();
      return rows
          .map(
              (row) => DriftMapper.toDomainTitle(row.readTable(_db.tmdbTitles)))
          .toList();
    });
  }

  Future<int> countTitlesFiltered({
    required String listName,
    String filterText = '',
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
  }) async {
    return _retryOnLocked(() async {
      final normalizedQuery = normalizeForSearch(filterText.trim());
      if (normalizedQuery.isNotEmpty) {
        final matchingIds = await _getMatchingTitleIds(
          listName: listName,
          normalizedQuery: normalizedQuery,
          filterMediaType: filterMediaType,
          filterGenres: filterGenres,
          filterExcludeGenres: filterExcludeGenres,
          filterByProviders: filterByProviders,
          filterProvidersIds: filterProvidersIds,
          filterRating: filterRating,
          pinned: pinned,
          includeOrdering: false,
        );
        return matchingIds.length;
      }

      final countExp = _db.tmdbTitles.id.count();
      final query = _db.selectOnly(_db.tmdbTitles).join([
        innerJoin(
          _db.userListEntries,
          _db.userListEntries.tmdbId.equalsExp(_db.tmdbTitles.tmdbId) &
              _db.userListEntries.mediaType.equalsExp(_db.tmdbTitles.mediaType),
        ),
      ])
        ..addColumns([countExp]);

      _applyFilters(
        query: query,
        listName: listName,
        filterMediaType: filterMediaType,
        filterGenres: filterGenres,
        filterExcludeGenres: filterExcludeGenres,
        filterByProviders: filterByProviders,
        filterProvidersIds: filterProvidersIds,
        filterRating: filterRating,
        pinned: pinned,
      );

      final result = await query.getSingle();
      return result.read(countExp) ?? 0;
    });
  }

  Future<bool> hasTitlesFiltered({
    required String listName,
    String filterText = '',
    String filterMediaType = '',
    List<int> filterGenres = const [],
    bool filterExcludeGenres = false,
    bool filterByProviders = false,
    List<int> filterProvidersIds = const [],
    RatingFilter filterRating = RatingFilter.all,
    bool? pinned,
  }) async {
    final count = await countTitlesFiltered(
      listName: listName,
      filterText: filterText,
      filterMediaType: filterMediaType,
      filterGenres: filterGenres,
      filterExcludeGenres: filterExcludeGenres,
      filterByProviders: filterByProviders,
      filterProvidersIds: filterProvidersIds,
      filterRating: filterRating,
      pinned: pinned,
    );
    return count > 0;
  }

  Stream<List<TitleComment>> watchCommentsForTitle(
      int tmdbId, String mediaType) {
    return (_db.select(_db.titleComments)
          ..where(
              (c) => c.tmdbId.equals(tmdbId) & c.mediaType.equals(mediaType))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .watch()
        .map((rows) => rows.map(DriftMapper.toDomainComment).toList());
  }

  Future<List<TitleComment>> getCommentsForTitle(
      int tmdbId, String mediaType) async {
    final rows = await (_db.select(_db.titleComments)
          ..where(
              (c) => c.tmdbId.equals(tmdbId) & c.mediaType.equals(mediaType))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .get();
    return rows.map(DriftMapper.toDomainComment).toList();
  }

  Future<void> saveComments(List<TitleComment> comments) async {
    if (comments.isEmpty) return;
    await _retryOnLocked(() async {
      await _db.batch((batch) {
        for (final comment in comments) {
          batch.insert(
            _db.titleComments,
            DriftMapper.toCompanionComment(comment),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    });
  }

  Future<void> syncCommentsForTitle(
    int tmdbId,
    String mediaType,
    List<TitleComment> remoteComments,
  ) async {
    await _retryOnLocked(() async {
      await _db.transaction(() async {
        final remoteIds = remoteComments.map((c) => c.id).toSet();

        final existing = await (_db.select(_db.titleComments)
              ..where((c) =>
                  c.tmdbId.equals(tmdbId) & c.mediaType.equals(mediaType)))
            .get();

        for (final row in existing) {
          if (!remoteIds.contains(row.id)) {
            await (_db.delete(_db.titleComments)
                  ..where((c) => c.id.equals(row.id)))
                .go();
          }
        }

        if (remoteComments.isNotEmpty) {
          await _db.batch((batch) {
            for (final comment in remoteComments) {
              batch.insert(
                _db.titleComments,
                DriftMapper.toCompanionComment(comment),
                mode: InsertMode.insertOrReplace,
              );
            }
          });
        }
      });
    });
  }

  Future<void> saveComment(TitleComment comment) async {
    await _retryOnLocked(() async {
      await _db.transaction(() async {
        await (_db.delete(_db.titleComments)
              ..where((c) =>
                  c.userId.equals(comment.userId) &
                  c.tmdbId.equals(comment.tmdbId) &
                  c.mediaType.equals(comment.mediaType) &
                  c.id.equals(comment.id).not()))
            .go();
        await _db
            .into(_db.titleComments)
            .insertOnConflictUpdate(DriftMapper.toCompanionComment(comment));
      });
    });
  }

  Future<void> deleteComment(String id) async {
    await _retryOnLocked(() async {
      await (_db.delete(_db.titleComments)..where((c) => c.id.equals(id))).go();
    });
  }
}
