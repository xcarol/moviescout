import 'package:material_ui/material_ui.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/settings/services/preferences_service.dart';
import 'package:moviescout/features/titles/services/tmdb_base_list_service.dart';
import 'package:moviescout/features/discovery/services/search_service.dart';
import 'package:moviescout/features/watchlist/services/rateslist_service.dart';
import 'package:moviescout/core/utils/api_constants.dart';
import 'package:moviescout/core/utils/app_constants.dart';
import 'package:moviescout/core/services/error_service.dart';

class ListController with ChangeNotifier {
  final TmdbBaseListService listService;
  late final TextEditingController textFilterController;
  final FocusNode searchFocusNode = FocusNode();
  final ScrollController scrollController = ScrollController();

  bool _isSortAsc = true;
  bool _showFilters = false;
  String _selectedType = '';
  String _selectedSort = '';
  List<String> _selectedGenres = [];
  bool _excludeGenres = false;
  bool _filterByProviders = false;
  RatingFilter _ratingFilter = RatingFilter.rated;
  List<int> _providerListIds = [];
  List<String> _titleTypes = [];
  List<String> _titleSorts = [];

  bool get isSearchList =>
      listService.listName == AppConstants.searchList ||
      listService is SearchService;

  late final String _showFiltersPreferencesName;
  late final String _textFilterPreferencesName;
  late final String _selectedGenresPreferencesName;
  late final String _excludeGenresPreferencesName;
  late final String _selectedTypePreferencesName;
  late final String _selectedSortPreferencesName;
  late final String _filterByProvidersPreferencesName;
  late final String _ratingFilterPreferencesName;
  late final String _sortPreferencesName;

  ListController(this.listService) {
    textFilterController = TextEditingController();
    _initPreferencesNames();
    _loadPreferences();
    listService.addListener(_onListServiceChanged);
  }

  bool get isSortAsc => _isSortAsc;
  bool get showFilters => _showFilters;
  String get selectedType => _selectedType;
  String get selectedSort => _selectedSort;
  List<String> get selectedGenres => _selectedGenres;
  bool get excludeGenres => _excludeGenres;
  bool get filterByProviders => _filterByProviders;
  RatingFilter get ratingFilter => _ratingFilter;
  List<int> get providerListIds => _providerListIds;
  List<String> get titleTypes => _titleTypes;
  List<String> get titleSorts => _titleSorts;

  bool get anyFilterActive =>
      _selectedGenres.isNotEmpty ||
      _filterByProviders ||
      textFilterController.text.isNotEmpty ||
      _ratingFilter == RatingFilter.seenOnly ||
      _ratingFilter == RatingFilter.followingOnly;

  bool get anyEffectiveFilterActive =>
      _selectedGenres.isNotEmpty ||
      (_filterByProviders && _providerListIds.isNotEmpty) ||
      textFilterController.text.isNotEmpty ||
      _ratingFilter == RatingFilter.seenOnly ||
      _ratingFilter == RatingFilter.followingOnly;

  RatingFilter get _defaultRatingFilter =>
      (listService.listName == AppConstants.rateslist ||
              listService is RateslistService)
          ? RatingFilter.rated
          : RatingFilter.all;

  String getSelectedSortLabel(AppLocalizations localizations) =>
      _optionToSortName(localizations, _selectedSort);

  String getSelectedTypeLabel(AppLocalizations localizations) =>
      _optionToTypeName(localizations, _selectedType);

  @override
  void dispose() {
    listService.removeListener(_onListServiceChanged);
    textFilterController.dispose();
    searchFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.jumpTo(0.0);
    }
  }

  void initializeControlLocalizations(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (isSearchList) {
      _titleTypes = [
        localizations.results,
        localizations.movies,
        localizations.tvshows,
        localizations.cast,
        localizations.collection,
      ];
    } else {
      _titleTypes = [
        localizations.allTypes,
        localizations.movies,
        localizations.tvshows,
        localizations.miniseries,
      ];
    }

    bool userRatingAvailable = listService.userRatingAvailable;

    _titleSorts = [
      if (isSearchList) localizations.sortRelevance,
      localizations.sortAlphabetically,
      localizations.sortRating,
      if (userRatingAvailable) localizations.sortUserRating,
      if (userRatingAvailable) localizations.sortDateRated,
      localizations.sortReleaseDate,
      localizations.sortRuntime,
      if (!isSearchList) localizations.sortAddedOrder,
    ];

    if (!userRatingAvailable &&
        (_selectedSort == SortOption.userRating ||
            _selectedSort == SortOption.dateRated)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _resetSort();
      });
    }
  }

  void onScrollNotification(ScrollNotification scrollInfo,
      [double? itemHeight]) {
    final metrics = scrollInfo.metrics;

    final bool isNearEnd = metrics.pixels > 0 && metrics.extentAfter < 500;
    final bool contentUnderfilled = listService.loadedItemCount > 0 &&
        metrics.maxScrollExtent < 100 &&
        metrics.viewportDimension > 0;

    if ((isNearEnd || contentUnderfilled) &&
        !listService.isLoading.value &&
        listService.hasMore) {
      listService.loadNextPage();
    }
  }

  void setFilterByProviders(bool value, {List<int>? providerIds}) {
    _filterByProviders = value;
    if (providerIds != null) {
      _providerListIds = List<int>.from(providerIds);
    }
    PreferencesService()
        .prefs
        .setBool(_filterByProvidersPreferencesName, value);
    listService.setProvidersFilter(_filterByProviders, _providerListIds);
    _scrollToTop();
    notifyListeners();
  }

  void setGenres(List<String> genres, bool excludeGenres) {
    _selectedGenres = genres;
    _excludeGenres = excludeGenres;
    PreferencesService()
        .prefs
        .setStringList(_selectedGenresPreferencesName, _selectedGenres);
    PreferencesService()
        .prefs
        .setBool(_excludeGenresPreferencesName, _excludeGenres);
    listService.setGenresFilter(_selectedGenres, _excludeGenres);
    _scrollToTop();
    notifyListeners();
  }

  void setProviderListIds(List<int> providerIds, {bool notify = true}) {
    _providerListIds = List<int>.from(providerIds);
    if (_providerListIds.isEmpty && _filterByProviders) {
      _filterByProviders = false;
      PreferencesService()
          .prefs
          .setBool(_filterByProvidersPreferencesName, false);
      if (notify) {
        notifyListeners();
      }
    }
    listService.setProvidersFilter(_filterByProviders, _providerListIds);
  }

  Future<void> setupFilters() async {
    try {
      await listService.setFilters(
        text: textFilterController.text,
        type: _selectedType,
        genres: _selectedGenres,
        excludeGenres: _excludeGenres,
        filterByProviders: _filterByProviders && _providerListIds.isNotEmpty,
        providerListIds: _providerListIds,
        ratingFilter: _ratingFilter,
        sort: _selectedSort,
        ascending: _isSortAsc,
      );
    } catch (e, stackTrace) {
      ErrorService.log(e, stackTrace: stackTrace, reportToCrashlytics: false);
    }
  }

  void setSelectedSort(BuildContext context, String localizedValue) {
    final sortOption = _sortNameToOption(context, localizedValue);
    _selectedSort = sortOption;
    PreferencesService()
        .prefs
        .setString(_selectedSortPreferencesName, _selectedSort);
    listService.setSort(_selectedSort, _isSortAsc);
    notifyListeners();
    _scrollToTop();
    notifyListeners();
  }

  void setSelectedType(BuildContext context, String localizedValue) {
    final localizations = AppLocalizations.of(context)!;
    final typeOption = _titleTypeToOption(localizedValue, localizations);
    _selectedType = typeOption;
    PreferencesService()
        .prefs
        .setString(_selectedTypePreferencesName, _selectedType);

    listService.setTypeFilter(_selectedType);
    _scrollToTop();
    notifyListeners();
  }

  void setTextFilter(String value) {
    PreferencesService().prefs.setString(_textFilterPreferencesName, value);
    listService.setTextFilter(value);
    _scrollToTop();
    notifyListeners();
  }

  void toggleFilters() {
    _showFilters = !_showFilters;
    PreferencesService()
        .prefs
        .setBool(_showFiltersPreferencesName, _showFilters);
    notifyListeners();
  }

  void toggleSortDirection() {
    _isSortAsc = !_isSortAsc;
    PreferencesService().prefs.setBool(_sortPreferencesName, _isSortAsc);
    listService.setSort(_selectedSort, _isSortAsc);
    notifyListeners();
    _scrollToTop();
    notifyListeners();
  }

  void setRatingFilter(RatingFilter value) {
    _ratingFilter = value;
    PreferencesService()
        .prefs
        .setInt(_ratingFilterPreferencesName, value.index);
    listService.setRatingFilter(value);
    _scrollToTop();
    notifyListeners();
  }

  void _initPreferencesNames() {
    _textFilterPreferencesName = '${listService.listName}_TextFilter';
    _showFiltersPreferencesName = '${listService.listName}_ShowFilters';
    _selectedTypePreferencesName = '${listService.listName}_SelectedType';
    _selectedGenresPreferencesName = '${listService.listName}_SelectedGenres';
    _excludeGenresPreferencesName = '${listService.listName}_ExcludeGenres';
    _filterByProvidersPreferencesName =
        '${listService.listName}_FilterByProviders';
    _sortPreferencesName = '${listService.listName}_Sort';
    _selectedSortPreferencesName = '${listService.listName}_SelectedSort';
    _ratingFilterPreferencesName = '${listService.listName}_RatingFilter';
  }

  void _loadPreferences() {
    final prefs = PreferencesService().prefs;
    textFilterController.text =
        prefs.getString(_textFilterPreferencesName) ?? '';
    _showFilters = prefs.getBool(_showFiltersPreferencesName) ?? false;
    _selectedType = prefs.getString(_selectedTypePreferencesName) ?? '';
    _selectedGenres = prefs.getStringList(_selectedGenresPreferencesName) ?? [];
    _excludeGenres = prefs.getBool(_excludeGenresPreferencesName) ?? false;
    _filterByProviders =
        prefs.getBool(_filterByProvidersPreferencesName) ?? false;
    _isSortAsc =
        prefs.getBool(_sortPreferencesName) ?? listService.defaultSortAsc;
    _selectedSort = prefs.getString(_selectedSortPreferencesName) ??
        listService.defaultSort;
    _ratingFilter = RatingFilter.values[
        prefs.getInt(_ratingFilterPreferencesName) ??
            _defaultRatingFilter.index];
    listService.applySortProperties(_selectedSort, _isSortAsc);
  }

  void _onListServiceChanged() {
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!listService.isLoading.value &&
          listService.hasMore &&
          listService.loadedItemCount > 0 &&
          scrollController.hasClients &&
          scrollController.position.maxScrollExtent < 100) {
        listService.loadNextPage();
      }
    });
  }

  void _resetSort() {
    _selectedSort =
        isSearchList ? SortOption.relevance : SortOption.alphabetically;
    PreferencesService()
        .prefs
        .setString(_selectedSortPreferencesName, _selectedSort);
    listService.setSort(_selectedSort, _isSortAsc);
    notifyListeners();
  }

  String _sortNameToOption(BuildContext context, String name) {
    final localizations = AppLocalizations.of(context)!;
    if (name == localizations.sortAlphabetically) {
      return SortOption.alphabetically;
    } else if (name == localizations.sortRelevance) {
      return SortOption.relevance;
    } else if (name == localizations.sortRating) {
      return SortOption.rating;
    } else if (name == localizations.sortUserRating) {
      return SortOption.userRating;
    } else if (name == localizations.sortDateRated) {
      return SortOption.dateRated;
    } else if (name == localizations.sortReleaseDate) {
      return SortOption.releaseDate;
    } else if (name == localizations.sortRuntime) {
      return SortOption.runtime;
    } else if (name == localizations.sortAddedOrder) {
      return SortOption.addedOrder;
    } else {
      return isSearchList ? SortOption.relevance : SortOption.alphabetically;
    }
  }

  String _titleTypeToOption(String type, [AppLocalizations? localizations]) {
    if (localizations == null) {
      return type;
    }

    if (type == localizations.movies) {
      return ApiConstants.movie;
    } else if (type == localizations.tvshows) {
      return ApiConstants.tv;
    } else if (type == localizations.miniseries) {
      return AppConstants.miniseries;
    } else if (type == localizations.cast) {
      return ApiConstants.person;
    } else if (type == localizations.collection) {
      return ApiConstants.collection;
    }
    return (type == localizations.allTypes || type == localizations.results)
        ? ''
        : type;
  }

  String _optionToTypeName(AppLocalizations localizations, String option) {
    if (option == ApiConstants.movie) {
      return localizations.movies;
    } else if (option == ApiConstants.tv) {
      return localizations.tvshows;
    } else if (option == AppConstants.miniseries) {
      return localizations.miniseries;
    } else if (option == ApiConstants.person) {
      return localizations.cast;
    } else if (option == ApiConstants.collection) {
      return localizations.collection;
    }
    return isSearchList ? localizations.results : localizations.allTypes;
  }

  String _optionToSortName(AppLocalizations localizations, String option) {
    if (option == SortOption.alphabetically) {
      return localizations.sortAlphabetically;
    } else if (option == SortOption.relevance) {
      return localizations.sortRelevance;
    } else if (option == SortOption.rating) {
      return localizations.sortRating;
    } else if (option == SortOption.userRating) {
      return localizations.sortUserRating;
    } else if (option == SortOption.dateRated) {
      return localizations.sortDateRated;
    } else if (option == SortOption.releaseDate) {
      return localizations.sortReleaseDate;
    } else if (option == SortOption.runtime) {
      return localizations.sortRuntime;
    } else if (option == SortOption.addedOrder) {
      return localizations.sortAddedOrder;
    }
    return isSearchList
        ? localizations.sortRelevance
        : localizations.sortAlphabetically;
  }
}
