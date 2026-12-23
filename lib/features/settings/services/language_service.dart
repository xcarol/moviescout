import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/features/titles/repositories/local_title_repository.dart';
import 'package:moviescout/features/settings/services/preferences_service.dart';
import 'package:moviescout/features/discovery/services/tmdb_genre_service.dart';
import 'package:moviescout/features/watchlist/services/uninitialized_titles_worker.dart';
import 'package:moviescout/core/utils/app_constants.dart';
import 'package:moviescout/core/utils/metadata_translator.dart';

class LanguageService with ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();

  factory LanguageService() {
    return _instance;
  }

  LanguageService._internal();

  String _currentLanguage =
      PreferencesService().prefs.getString(AppConstants.language) ??
          AppConstants.catalan;

  String get currentLanguage => _currentLanguage;

  Locale get locale => parseLocale(_currentLanguage);

  static Locale parseLocale(String localeString) {
    final parts = localeString.split('-');
    if (parts.length == 2) {
      return Locale(parts[0], parts[1]);
    }
    return Locale(parts[0]);
  }

  Future<void> setLanguage(String languageCode) async {
    if (_currentLanguage == languageCode) return;
    _currentLanguage = languageCode;
    PreferencesService().prefs.setString(AppConstants.language, languageCode);
    notifyListeners();

    await TmdbGenreService().reload();
    await LocalTitleRepository().markAllTitlesUninitialized();
    UninitializedTitlesWorker.dispatch();
    unawaited(SupabaseAuthService().syncUserLocale(languageCode));
  }

  String getLanguageName(String? languageCode) {
    if (languageCode == null) return '';
    return MetadataTranslator.translateLanguage(languageCode, _currentLanguage);
  }
}
