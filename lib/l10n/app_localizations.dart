import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_eu.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gl.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
    Locale('eu'),
    Locale('fr'),
    Locale('gl'),
    Locale('it'),
    Locale('pt'),
    Locale('pt', 'PT')
  ];

  /// No description provided for @notificationDownloadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading Title Details'**
  String get notificationDownloadingTitle;

  /// No description provided for @notificationFetchingData.
  ///
  /// In en, this message translates to:
  /// **'Fetching data for titles ({progress}/{total})...'**
  String notificationFetchingData(int progress, int total);

  /// No description provided for @notificationUpdatingProviders.
  ///
  /// In en, this message translates to:
  /// **'Updating Providers'**
  String get notificationUpdatingProviders;

  /// No description provided for @notificationCheckingAvailability.
  ///
  /// In en, this message translates to:
  /// **'Checking availability for titles ({progress}/{total})...'**
  String notificationCheckingAvailability(int progress, int total);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MovieScout'**
  String get appTitle;

  /// No description provided for @catalan.
  ///
  /// In en, this message translates to:
  /// **'Català'**
  String get catalan;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español (España)'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get italian;

  /// No description provided for @portugueseBr.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get portugueseBr;

  /// No description provided for @portuguesePt.
  ///
  /// In en, this message translates to:
  /// **'Português (Portugal)'**
  String get portuguesePt;

  /// No description provided for @basque.
  ///
  /// In en, this message translates to:
  /// **'Euskara'**
  String get basque;

  /// No description provided for @galician.
  ///
  /// In en, this message translates to:
  /// **'Galego'**
  String get galician;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select the language'**
  String get selectLanguage;

  /// No description provided for @messageEmptyLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to MovieScout'**
  String get messageEmptyLogin;

  /// No description provided for @searchAiHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the movie or TV show you are looking for...'**
  String get searchAiHint;

  /// No description provided for @searchBarHint.
  ///
  /// In en, this message translates to:
  /// **'Movies, TV shows, people...'**
  String get searchBarHint;

  /// No description provided for @searchAiTooltip.
  ///
  /// In en, this message translates to:
  /// **'Smart Search (AI)'**
  String get searchAiTooltip;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchPerson.
  ///
  /// In en, this message translates to:
  /// **'Search for somebody'**
  String get searchPerson;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @searchProvider.
  ///
  /// In en, this message translates to:
  /// **'Search for a platform'**
  String get searchProvider;

  /// No description provided for @trailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get trailer;

  /// No description provided for @includeGenres.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get includeGenres;

  /// No description provided for @excludeGenres.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get excludeGenres;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get username;

  /// No description provided for @anonymousUser.
  ///
  /// In en, this message translates to:
  /// **'Anonymous user'**
  String get anonymousUser;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged in succesfully.'**
  String get loginSuccess;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Username or password incorrect.'**
  String get loginFailed;

  /// No description provided for @logoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged out succesfully.'**
  String get logoutSuccess;

  /// No description provided for @loginToTmdb.
  ///
  /// In en, this message translates to:
  /// **'Sign in to TMDb'**
  String get loginToTmdb;

  /// No description provided for @completeLoginToTmdb.
  ///
  /// In en, this message translates to:
  /// **'Complete sign in process'**
  String get completeLoginToTmdb;

  /// No description provided for @signInToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'User must be logged in to add titles.'**
  String get signInToWatchlist;

  /// No description provided for @tvShow.
  ///
  /// In en, this message translates to:
  /// **'Tv show'**
  String get tvShow;

  /// No description provided for @movie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get movie;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @imdbImport.
  ///
  /// In en, this message translates to:
  /// **'IMDB Import'**
  String get imdbImport;

  /// No description provided for @imdbImportHint.
  ///
  /// In en, this message translates to:
  /// **'Select an IMDB export CSV file'**
  String get imdbImportHint;

  /// No description provided for @imdbImportWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Import Watchlist'**
  String get imdbImportWatchlist;

  /// No description provided for @imdbImportRateslist.
  ///
  /// In en, this message translates to:
  /// **'Import Rates'**
  String get imdbImportRateslist;

  /// No description provided for @missingDescription.
  ///
  /// In en, this message translates to:
  /// **'Missing description'**
  String get missingDescription;

  /// No description provided for @flatrateProviders.
  ///
  /// In en, this message translates to:
  /// **'Flatrate'**
  String get flatrateProviders;

  /// No description provided for @rentProviders.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rentProviders;

  /// No description provided for @buyProviders.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyProviders;

  /// No description provided for @freeProviders.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get freeProviders;

  /// No description provided for @adsProviders.
  ///
  /// In en, this message translates to:
  /// **'With ads'**
  String get adsProviders;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get allTypes;

  /// No description provided for @movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get movies;

  /// No description provided for @tvshows.
  ///
  /// In en, this message translates to:
  /// **'Tv Shows'**
  String get tvshows;

  /// No description provided for @miniseries.
  ///
  /// In en, this message translates to:
  /// **'Miniseries'**
  String get miniseries;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @seeCollection.
  ///
  /// In en, this message translates to:
  /// **'See collection'**
  String get seeCollection;

  /// No description provided for @sortAlphabetically.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get sortAlphabetically;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortUserRating.
  ///
  /// In en, this message translates to:
  /// **'Rating (Mine)'**
  String get sortUserRating;

  /// No description provided for @sortReleaseDate.
  ///
  /// In en, this message translates to:
  /// **'Release date'**
  String get sortReleaseDate;

  /// No description provided for @sortRuntime.
  ///
  /// In en, this message translates to:
  /// **'Runtime'**
  String get sortRuntime;

  /// No description provided for @sortDateRated.
  ///
  /// In en, this message translates to:
  /// **'Rated date'**
  String get sortDateRated;

  /// No description provided for @sortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get sortRelevance;

  /// No description provided for @sortAddedOrder.
  ///
  /// In en, this message translates to:
  /// **'Added date'**
  String get sortAddedOrder;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @titles.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get titles;

  /// No description provided for @rate_date.
  ///
  /// In en, this message translates to:
  /// **'Rated date'**
  String get rate_date;

  /// No description provided for @your_rate.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get your_rate;

  /// No description provided for @reset_rate.
  ///
  /// In en, this message translates to:
  /// **'Reset rating'**
  String get reset_rate;

  /// No description provided for @emptyRates.
  ///
  /// In en, this message translates to:
  /// **'You have not been rated any title yet.'**
  String get emptyRates;

  /// No description provided for @seen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seen;

  /// No description provided for @markAsSeen.
  ///
  /// In en, this message translates to:
  /// **'Mark as seen'**
  String get markAsSeen;

  /// No description provided for @ratedOnly.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get ratedOnly;

  /// No description provided for @seenOnly.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seenOnly;

  /// No description provided for @followingOnly.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingOnly;

  /// No description provided for @watchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlistTitle;

  /// No description provided for @rateslistTitle.
  ///
  /// In en, this message translates to:
  /// **'Rated list'**
  String get rateslistTitle;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @originaTitle.
  ///
  /// In en, this message translates to:
  /// **'Original title'**
  String get originaTitle;

  /// No description provided for @originalLanguage.
  ///
  /// In en, this message translates to:
  /// **'Original language'**
  String get originalLanguage;

  /// No description provided for @originCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get originCountry;

  /// No description provided for @defaultScheme.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultScheme;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About...'**
  String get about;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'MovieScout is your movie and TV series tracker powered by TMDB, OMDb & JustWatch.'**
  String get aboutDescription;

  /// No description provided for @aboutGithub.
  ///
  /// In en, this message translates to:
  /// **'Visit project on '**
  String get aboutGithub;

  /// No description provided for @apiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get apiDisclaimer;

  /// No description provided for @privacyDisclaimerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Read the '**
  String get privacyDisclaimerPrefix;

  /// No description provided for @privacyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get privacyDisclaimer;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @providersTitle.
  ///
  /// In en, this message translates to:
  /// **'Content platforms'**
  String get providersTitle;

  /// No description provided for @providers.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get providers;

  /// No description provided for @filterByProviders.
  ///
  /// In en, this message translates to:
  /// **'Only available'**
  String get filterByProviders;

  /// No description provided for @noProvidersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No platforms available'**
  String get noProvidersAvailable;

  /// No description provided for @discoverlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverlistTitle;

  /// No description provided for @notReleasedYet.
  ///
  /// In en, this message translates to:
  /// **'Not release yet'**
  String get notReleasedYet;

  /// No description provided for @unknownDuration.
  ///
  /// In en, this message translates to:
  /// **'Runtime not specified.'**
  String get unknownDuration;

  /// No description provided for @cast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get cast;

  /// No description provided for @crew.
  ///
  /// In en, this message translates to:
  /// **'Crew'**
  String get crew;

  /// No description provided for @seeThemAll.
  ///
  /// In en, this message translates to:
  /// **'See them all'**
  String get seeThemAll;

  /// No description provided for @ratedCredits.
  ///
  /// In en, this message translates to:
  /// **'Rated credits'**
  String get ratedCredits;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get birthDate;

  /// No description provided for @deathDate.
  ///
  /// In en, this message translates to:
  /// **'Deathdate'**
  String get deathDate;

  /// No description provided for @placeOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Place of birth'**
  String get placeOfBirth;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @job.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get job;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @watchingNow.
  ///
  /// In en, this message translates to:
  /// **'Watching now'**
  String get watchingNow;

  /// No description provided for @pinLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of 5 pinned titles.'**
  String get pinLimitReached;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Now available!'**
  String get notificationTitle;

  /// No description provided for @notificationBody.
  ///
  /// In en, this message translates to:
  /// **'{title} is now available on {provider}.'**
  String notificationBody(Object title, Object provider);

  /// No description provided for @notificationNewSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'New season!'**
  String get notificationNewSeasonTitle;

  /// No description provided for @notificationNewSeasonBody.
  ///
  /// In en, this message translates to:
  /// **'New season of {title} available on {provider}.'**
  String notificationNewSeasonBody(Object title, Object provider);

  /// No description provided for @selectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select region'**
  String get selectRegion;

  /// No description provided for @searchRegion.
  ///
  /// In en, this message translates to:
  /// **'Search region'**
  String get searchRegion;

  /// No description provided for @regionAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic detection (IP)'**
  String get regionAuto;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLink;

  /// No description provided for @director.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get director;

  /// No description provided for @creator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get creator;

  /// No description provided for @writer.
  ///
  /// In en, this message translates to:
  /// **'Writer'**
  String get writer;

  /// No description provided for @seasonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}seas'**
  String seasonsCount(Object count);

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'You need to allow notifications in the system settings.'**
  String get notificationsPermissionRequired;

  /// No description provided for @notificationsPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'To receive updates on movie availability and new seasons, you must enable notifications in your system settings.'**
  String get notificationsPermissionDescription;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @errorMessageGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again later.'**
  String get errorMessageGeneric;

  /// No description provided for @notificationsHistory.
  ///
  /// In en, this message translates to:
  /// **'Last notifications'**
  String get notificationsHistory;

  /// No description provided for @notifyCompleteSeason.
  ///
  /// In en, this message translates to:
  /// **'Notify complete season'**
  String get notifyCompleteSeason;

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @selectSeason.
  ///
  /// In en, this message translates to:
  /// **'See the seasons'**
  String get selectSeason;

  /// No description provided for @seasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Season {count}'**
  String seasonLabel(Object count);

  /// No description provided for @notifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify new seasons'**
  String get notifyTitle;

  /// No description provided for @notifyMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to be notified when a new season airs?'**
  String get notifyMessage;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @inRoleContext.
  ///
  /// In en, this message translates to:
  /// **' in {context}'**
  String inRoleContext(Object context);

  /// No description provided for @episodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Episode {count}'**
  String episodeLabel(Object count);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @showEditContent.
  ///
  /// In en, this message translates to:
  /// **'Show edit button'**
  String get showEditContent;

  /// No description provided for @translations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get translations;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @autoTranslation.
  ///
  /// In en, this message translates to:
  /// **'Automatic Translation'**
  String get autoTranslation;

  /// No description provided for @originalText.
  ///
  /// In en, this message translates to:
  /// **'Original Text'**
  String get originalText;

  /// No description provided for @addToHomeScreen.
  ///
  /// In en, this message translates to:
  /// **'Add to Home Screen'**
  String get addToHomeScreen;

  /// No description provided for @shortcutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add shortcut'**
  String get shortcutFailed;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @watchOn.
  ///
  /// In en, this message translates to:
  /// **'More information'**
  String get watchOn;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @enableAiTranslation.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get enableAiTranslation;

  /// No description provided for @aiSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Artificial Intelligence'**
  String get aiSettingsTitle;

  /// No description provided for @aiSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smart search and AI features'**
  String get aiSettingsSubtitle;

  /// No description provided for @aiProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Provider'**
  String get aiProviderLabel;

  /// No description provided for @aiGoogleSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'AI features allow you to find movies and TV shows based on natural language descriptions and more smart tools. To use them at no cost, you can get a free API key at Google AI Studio (no credit card required).'**
  String get aiGoogleSettingsDescription;

  /// No description provided for @aiGoogleGetApiKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Get API key at Google AI Studio'**
  String get aiGoogleGetApiKeyButton;

  /// No description provided for @aiGoogleApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Google AI Studio API Key'**
  String get aiGoogleApiKeyLabel;

  /// No description provided for @aiGoogleApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'AIzaSy...'**
  String get aiGoogleApiKeyHint;

  /// No description provided for @aiGoogleModelCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. gemini-3.1-flash-lite-preview'**
  String get aiGoogleModelCustomHint;

  /// No description provided for @aiGoogleDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the Google AI Studio API key from this device?'**
  String get aiGoogleDeleteConfirmMessage;

  /// No description provided for @aiOpenRouterSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'AI features allow you to find movies and TV shows based on natural language descriptions and more smart tools. To use them, you can get a free API key at OpenRouter (no credit card required).'**
  String get aiOpenRouterSettingsDescription;

  /// No description provided for @aiOpenRouterGetApiKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Get API key at OpenRouter'**
  String get aiOpenRouterGetApiKeyButton;

  /// No description provided for @aiOpenRouterApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter API Key'**
  String get aiOpenRouterApiKeyLabel;

  /// No description provided for @aiOpenRouterApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'sk-or-v1-...'**
  String get aiOpenRouterApiKeyHint;

  /// No description provided for @aiSaveKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get aiSaveKeyButton;

  /// No description provided for @aiDeleteKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiDeleteKeyButton;

  /// No description provided for @aiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved successfully'**
  String get aiKeySaved;

  /// No description provided for @aiKeyCleared.
  ///
  /// In en, this message translates to:
  /// **'API key deleted'**
  String get aiKeyCleared;

  /// No description provided for @aiStatusNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'API key not configured'**
  String get aiStatusNotConfigured;

  /// No description provided for @aiModelLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Model'**
  String get aiModelLabel;

  /// No description provided for @aiModelHelper.
  ///
  /// In en, this message translates to:
  /// **'Select the model to use for searches and translations. Free models do not consume credits.'**
  String get aiModelHelper;

  /// No description provided for @aiThinkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Thinking level'**
  String get aiThinkingLabel;

  /// No description provided for @aiThinkingHelper.
  ///
  /// In en, this message translates to:
  /// **'Controls the model\'s reasoning depth. Higher levels improve quality but may take longer.'**
  String get aiThinkingHelper;

  /// No description provided for @aiThinkingLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiThinkingLow;

  /// No description provided for @aiThinkingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get aiThinkingMedium;

  /// No description provided for @aiThinkingHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiThinkingHigh;

  /// No description provided for @aiOpenRouterModelFreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Free (openrouter/free)'**
  String get aiOpenRouterModelFreeLabel;

  /// No description provided for @aiOpenRouterModelAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic (openrouter/auto)'**
  String get aiOpenRouterModelAutoLabel;

  /// No description provided for @aiModelCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom model...'**
  String get aiModelCustomLabel;

  /// No description provided for @aiOpenRouterModelCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. meta-llama/llama-3.3-70b-instruct'**
  String get aiOpenRouterModelCustomHint;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @aiDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete API Key'**
  String get aiDeleteConfirmTitle;

  /// No description provided for @aiOpenRouterDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the API key? Note that OpenRouter does not allow viewing the key once created and you will need to generate a new one if you do not have it saved.'**
  String get aiOpenRouterDeleteConfirmMessage;

  /// No description provided for @searchTimeout.
  ///
  /// In en, this message translates to:
  /// **'The search took too long to respond. Please try again.'**
  String get searchTimeout;

  /// No description provided for @aiSearchTimeout.
  ///
  /// In en, this message translates to:
  /// **'The AI search timed out. Try using a less specific or shorter description.'**
  String get aiSearchTimeout;

  /// No description provided for @aiSearchError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred during AI search. Please try again.'**
  String get aiSearchError;

  /// No description provided for @aiTranslationTimeout.
  ///
  /// In en, this message translates to:
  /// **'AI translation took too long to respond. Please try again later or switch models.'**
  String get aiTranslationTimeout;

  /// No description provided for @aiTranslationError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred during AI translation. Please try again.'**
  String get aiTranslationError;

  /// No description provided for @aiRateLimitWithSeconds.
  ///
  /// In en, this message translates to:
  /// **'API rate limit exceeded. Please wait {seconds} seconds before trying again.'**
  String aiRateLimitWithSeconds(int seconds);

  /// No description provided for @aiRateLimitGeneric.
  ///
  /// In en, this message translates to:
  /// **'API rate limit exceeded. Please wait a moment before trying again.'**
  String get aiRateLimitGeneric;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save and sync your lists and ratings.'**
  String get loginSubtitle;

  /// No description provided for @googleSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignInButton;

  /// No description provided for @tmdbAccount.
  ///
  /// In en, this message translates to:
  /// **'TMDb Account'**
  String get tmdbAccount;

  /// No description provided for @tmdbImport.
  ///
  /// In en, this message translates to:
  /// **'TMDb Import'**
  String get tmdbImport;

  /// No description provided for @tmdbImportScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'TMDb Import'**
  String get tmdbImportScreenTitle;

  /// No description provided for @tmdbImportScreenHeader.
  ///
  /// In en, this message translates to:
  /// **'Import your TMDb data'**
  String get tmdbImportScreenHeader;

  /// No description provided for @tmdbImportScreenBody.
  ///
  /// In en, this message translates to:
  /// **'You can import your watchlist and ratings from your TMDb account into your MovieScout account. You will need to log in to TMDb. Once the import is complete, your TMDb session will be automatically closed.'**
  String get tmdbImportScreenBody;

  /// No description provided for @tmdbImportStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Import'**
  String get tmdbImportStartButton;

  /// No description provided for @tmdbImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully!'**
  String get tmdbImportSuccess;

  /// No description provided for @tmdbImportDownloadingWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Downloading watchlist...'**
  String get tmdbImportDownloadingWatchlist;

  /// No description provided for @tmdbImportDownloadingRateslist.
  ///
  /// In en, this message translates to:
  /// **'Downloading ratings...'**
  String get tmdbImportDownloadingRateslist;

  /// No description provided for @tmdbImportDownloadingEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Downloading rated episodes...'**
  String get tmdbImportDownloadingEpisodes;

  /// No description provided for @tmdbImportWatchlistCount.
  ///
  /// In en, this message translates to:
  /// **'{count} titles in watchlist'**
  String tmdbImportWatchlistCount(Object count);

  /// No description provided for @tmdbImportRateslistCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rated titles'**
  String tmdbImportRateslistCount(Object count);

  /// No description provided for @tmdbImportEpisodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rated episodes'**
  String tmdbImportEpisodesCount(Object count);

  /// No description provided for @tmdbImportUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with account'**
  String get tmdbImportUploadTitle;

  /// No description provided for @tmdbImportUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading to your account...'**
  String get tmdbImportUploading;

  /// No description provided for @tmdbImportUploadedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items uploaded to your account'**
  String tmdbImportUploadedCount(Object count);

  /// No description provided for @tmdbImportError.
  ///
  /// In en, this message translates to:
  /// **'Error importing data'**
  String get tmdbImportError;

  /// No description provided for @tmdbImportConsentText.
  ///
  /// In en, this message translates to:
  /// **'The import will securely add your TMDb lists and ratings to your MovieScout account.'**
  String get tmdbImportConsentText;

  /// No description provided for @loginConsentText.
  ///
  /// In en, this message translates to:
  /// **'By signing in, you agree to store your data on MovieScout\'s servers for cross-device synchronization, according to our '**
  String get loginConsentText;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'terms of service'**
  String get termsOfService;

  /// No description provided for @andThe.
  ///
  /// In en, this message translates to:
  /// **' and the '**
  String get andThe;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action is irreversible and will permanently delete all your lists and data.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted successfully'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'Error deleting account'**
  String get deleteAccountError;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get addComment;

  /// No description provided for @editComment.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editComment;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get writeComment;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noCommentsYet;

  /// No description provided for @signInToComment.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add a comment'**
  String get signInToComment;

  /// No description provided for @deleteCommentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your comment?'**
  String get deleteCommentConfirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @followingTab.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingTab;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// No description provided for @latestRatedTitles.
  ///
  /// In en, this message translates to:
  /// **'Latest rated titles'**
  String get latestRatedTitles;

  /// No description provided for @emptyFollowingList.
  ///
  /// In en, this message translates to:
  /// **'You are not following any users yet.'**
  String get emptyFollowingList;

  /// No description provided for @emptyFollowingSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for users to follow them and see their activity.'**
  String get emptyFollowingSearchHint;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get searchUsers;

  /// No description provided for @searchUsersPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search for a user...'**
  String get searchUsersPlaceholder;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @networkErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Please check your internet connection.'**
  String get networkErrorMessage;

  /// No description provided for @publicProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get publicProfileTitle;

  /// No description provided for @publicProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable your public profile to share what you watch with the community'**
  String get publicProfileSubtitle;

  /// No description provided for @privateProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'This profile is private'**
  String get privateProfileMessage;

  /// No description provided for @enablePublicProfileBanner.
  ///
  /// In en, this message translates to:
  /// **'Enable your public profile to share what you watch with the community. It can be disabled from settings.'**
  String get enablePublicProfileBanner;

  /// No description provided for @enablePublicProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Enable public profile'**
  String get enablePublicProfileButton;

  /// No description provided for @noWatchingNowTitles.
  ///
  /// In en, this message translates to:
  /// **'Not watching any title right now'**
  String get noWatchingNowTitles;

  /// No description provided for @noRatedTitles.
  ///
  /// In en, this message translates to:
  /// **'No rated titles'**
  String get noRatedTitles;

  /// No description provided for @communityTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Community tab'**
  String get communityTabTitle;

  /// No description provided for @communityTabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the community tab in the navigation bar'**
  String get communityTabSubtitle;

  /// No description provided for @emptyFollowingCommunityHint.
  ///
  /// In en, this message translates to:
  /// **'You can hide this tab from settings if you do not use it.'**
  String get emptyFollowingCommunityHint;

  /// No description provided for @shareAppCommunityPrompt.
  ///
  /// In en, this message translates to:
  /// **'Share MovieScout with your acquaintances and start creating your community.'**
  String get shareAppCommunityPrompt;

  /// No description provided for @shareAppButton.
  ///
  /// In en, this message translates to:
  /// **'Share MovieScout'**
  String get shareAppButton;

  /// No description provided for @shareAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Join MovieScout to discover and share movies and series!'**
  String get shareAppMessage;

  /// No description provided for @shareAppGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Install on Google Play:'**
  String get shareAppGooglePlay;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get settingsSectionCommunity;

  /// No description provided for @settingsSectionTools.
  ///
  /// In en, this message translates to:
  /// **'Tools & Features'**
  String get settingsSectionTools;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data & Import'**
  String get settingsSectionData;

  /// No description provided for @settingsNotificationsEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Availability alerts active'**
  String get settingsNotificationsEnabledSubtitle;

  /// No description provided for @settingsNotificationsDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Availability alerts disabled'**
  String get settingsNotificationsDisabledSubtitle;

  /// No description provided for @settingsNotifySeasonComplete.
  ///
  /// In en, this message translates to:
  /// **'Notifies when full season is available'**
  String get settingsNotifySeasonComplete;

  /// No description provided for @settingsNotifySeasonFirstEp.
  ///
  /// In en, this message translates to:
  /// **'Notifies only on first episode premiere'**
  String get settingsNotifySeasonFirstEp;

  /// No description provided for @settingsProvidersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} platforms selected'**
  String settingsProvidersCount(Object count);

  /// No description provided for @settingsProvidersNone.
  ///
  /// In en, this message translates to:
  /// **'No platforms selected'**
  String get settingsProvidersNone;

  /// No description provided for @settingsAiConfigured.
  ///
  /// In en, this message translates to:
  /// **'API key configured'**
  String get settingsAiConfigured;

  /// No description provided for @settingsAiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No API key configured'**
  String get settingsAiNotConfigured;

  /// No description provided for @settingsProfilePublic.
  ///
  /// In en, this message translates to:
  /// **'Visible to community'**
  String get settingsProfilePublic;

  /// No description provided for @settingsProfilePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private profile'**
  String get settingsProfilePrivate;

  /// No description provided for @settingsCommunityVisible.
  ///
  /// In en, this message translates to:
  /// **'Visible in navigation bar'**
  String get settingsCommunityVisible;

  /// No description provided for @settingsCommunityHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get settingsCommunityHidden;

  /// No description provided for @settingsEditVisible.
  ///
  /// In en, this message translates to:
  /// **'Visible on title details'**
  String get settingsEditVisible;

  /// No description provided for @settingsEditHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get settingsEditHidden;

  /// No description provided for @settingsImdbSubtitle.
  ///
  /// In en, this message translates to:
  /// **'CSV file (watchlist and ratings)'**
  String get settingsImdbSubtitle;

  /// No description provided for @settingsTmdbSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watchlist and ratings'**
  String get settingsTmdbSubtitle;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Irreversible action'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// No description provided for @settingsInfoProvidersTitle.
  ///
  /// In en, this message translates to:
  /// **'Content Platforms'**
  String get settingsInfoProvidersTitle;

  /// No description provided for @settingsInfoProvidersIntro.
  ///
  /// In en, this message translates to:
  /// **'How does MovieScout use your platforms?'**
  String get settingsInfoProvidersIntro;

  /// No description provided for @settingsInfoProvidersItem1Title.
  ///
  /// In en, this message translates to:
  /// **'Availability alerts'**
  String get settingsInfoProvidersItem1Title;

  /// No description provided for @settingsInfoProvidersItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'MovieScout periodically updates each title in your watchlist from TMDb (with streaming data from JustWatch) to detect where it is showing. If it matches any platform selected here, you get notified.'**
  String get settingsInfoProvidersItem1Desc;

  /// No description provided for @settingsInfoProvidersItem2Title.
  ///
  /// In en, this message translates to:
  /// **'Search and list filters'**
  String get settingsInfoProvidersItem2Title;

  /// No description provided for @settingsInfoProvidersItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'Filter the catalog quickly to see only what you can watch with your active subscriptions.'**
  String get settingsInfoProvidersItem2Desc;

  /// No description provided for @settingsInfoProvidersItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Regional catalog'**
  String get settingsInfoProvidersItem3Title;

  /// No description provided for @settingsInfoProvidersItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'Platform availability adapts automatically to your selected region in settings.'**
  String get settingsInfoProvidersItem3Desc;

  /// No description provided for @settingsInfoNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'How Notifications Work'**
  String get settingsInfoNotificationsTitle;

  /// No description provided for @settingsInfoNotificationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Automatic availability alerts'**
  String get settingsInfoNotificationsIntro;

  /// No description provided for @settingsInfoNotificationsItem1Title.
  ///
  /// In en, this message translates to:
  /// **'Watchlist releases'**
  String get settingsInfoNotificationsItem1Title;

  /// No description provided for @settingsInfoNotificationsItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'Get notified when a title from your watchlist becomes available on your chosen platforms.'**
  String get settingsInfoNotificationsItem1Desc;

  /// No description provided for @settingsInfoNotificationsItem2Title.
  ///
  /// In en, this message translates to:
  /// **'New series seasons'**
  String get settingsInfoNotificationsItem2Title;

  /// No description provided for @settingsInfoNotificationsItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'By default you are alerted on the first episode. If complete season is enabled, alerts wait until the full season airs.'**
  String get settingsInfoNotificationsItem2Desc;

  /// No description provided for @settingsInfoNotificationsItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Background checks'**
  String get settingsInfoNotificationsItem3Title;

  /// No description provided for @settingsInfoNotificationsItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'MovieScout checks for updates quietly in the background without draining your battery.'**
  String get settingsInfoNotificationsItem3Desc;

  /// No description provided for @settingsInfoAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Artificial Intelligence'**
  String get settingsInfoAiTitle;

  /// No description provided for @settingsInfoAiIntro.
  ///
  /// In en, this message translates to:
  /// **'Enhancements in translation and search'**
  String get settingsInfoAiIntro;

  /// No description provided for @settingsInfoAiItem1Title.
  ///
  /// In en, this message translates to:
  /// **'Contextual translations'**
  String get settingsInfoAiItem1Title;

  /// No description provided for @settingsInfoAiItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'Generates natural synopses and title translations adapted to cinematic context when not available in your language.'**
  String get settingsInfoAiItem1Desc;

  /// No description provided for @settingsInfoAiItem2Title.
  ///
  /// In en, this message translates to:
  /// **'Smart search'**
  String get settingsInfoAiItem2Title;

  /// No description provided for @settingsInfoAiItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'Find movies by describing scenes, plot points, or themes even if you do not recall the title.'**
  String get settingsInfoAiItem2Desc;

  /// No description provided for @settingsInfoAiItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Secure API key'**
  String get settingsInfoAiItem3Title;

  /// No description provided for @settingsInfoAiItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'Your API key is stored securely on your device and only used for your direct requests.'**
  String get settingsInfoAiItem3Desc;

  /// No description provided for @settingsInfoAiNote.
  ///
  /// In en, this message translates to:
  /// **'Important: Free AI models may experience slower response times or temporary rate limits.'**
  String get settingsInfoAiNote;

  /// No description provided for @settingsInfoProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Public Profile & Community'**
  String get settingsInfoProfileTitle;

  /// No description provided for @settingsInfoProfileIntro.
  ///
  /// In en, this message translates to:
  /// **'The social side of MovieScout'**
  String get settingsInfoProfileIntro;

  /// No description provided for @settingsInfoProfileItem1Title.
  ///
  /// In en, this message translates to:
  /// **'Share your activity'**
  String get settingsInfoProfileItem1Title;

  /// No description provided for @settingsInfoProfileItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'Allow others to find your profile, follow you, and see what you are watching and your ratings.'**
  String get settingsInfoProfileItem1Desc;

  /// No description provided for @settingsInfoProfileItem2Title.
  ///
  /// In en, this message translates to:
  /// **'Full privacy control'**
  String get settingsInfoProfileItem2Title;

  /// No description provided for @settingsInfoProfileItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'Switch to private mode anytime. Only public titles and ratings are shared, never personal data or keys.'**
  String get settingsInfoProfileItem2Desc;

  /// No description provided for @settingsInfoProfileItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Community tab'**
  String get settingsInfoProfileItem3Title;

  /// No description provided for @settingsInfoProfileItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the community tab in the bottom bar based on your preference.'**
  String get settingsInfoProfileItem3Desc;

  /// No description provided for @settingsInfoEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Collaboration and Editing on TMDb'**
  String get settingsInfoEditTitle;

  /// No description provided for @settingsInfoEditIntro.
  ///
  /// In en, this message translates to:
  /// **'Help grow the open database and improve movie information.'**
  String get settingsInfoEditIntro;

  /// No description provided for @settingsInfoEditItem1Title.
  ///
  /// In en, this message translates to:
  /// **'Direct access from title details'**
  String get settingsInfoEditItem1Title;

  /// No description provided for @settingsInfoEditItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'Displays a pencil icon on movie and series details to quickly open their editing page on TMDb.'**
  String get settingsInfoEditItem1Desc;

  /// No description provided for @settingsInfoEditItem2Title.
  ///
  /// In en, this message translates to:
  /// **'Community and open data'**
  String get settingsInfoEditItem2Title;

  /// No description provided for @settingsInfoEditItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'All MovieScout information comes from The Movie Database (TMDb), a collaborative project maintained by the community.'**
  String get settingsInfoEditItem2Desc;

  /// No description provided for @settingsInfoEditItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Content and translation improvements'**
  String get settingsInfoEditItem3Title;

  /// No description provided for @settingsInfoEditItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'You can add or correct titles, overviews, and details in any language for the entire community to enjoy.'**
  String get settingsInfoEditItem3Desc;

  /// No description provided for @settingsInfoEditNote.
  ///
  /// In en, this message translates to:
  /// **'To edit content on TMDb, you only need to sign in with a free account at themoviedb.org.'**
  String get settingsInfoEditNote;

  /// No description provided for @spanishLatam.
  ///
  /// In en, this message translates to:
  /// **'Español (Latinoamérica)'**
  String get spanishLatam;

  /// No description provided for @discoveryResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get discoveryResetFilters;

  /// No description provided for @discoveryThemeAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get discoveryThemeAny;

  /// No description provided for @discoveryThemeSpace.
  ///
  /// In en, this message translates to:
  /// **'Space & Universe'**
  String get discoveryThemeSpace;

  /// No description provided for @discoveryThemeTimeTravel.
  ///
  /// In en, this message translates to:
  /// **'Time Travel & Multiverse'**
  String get discoveryThemeTimeTravel;

  /// No description provided for @discoveryThemeDystopiaAi.
  ///
  /// In en, this message translates to:
  /// **'Dystopia, AI & Cyberpunk'**
  String get discoveryThemeDystopiaAi;

  /// No description provided for @discoveryThemeHeist.
  ///
  /// In en, this message translates to:
  /// **'Heists & Scams'**
  String get discoveryThemeHeist;

  /// No description provided for @discoveryThemeWhodunit.
  ///
  /// In en, this message translates to:
  /// **'Mystery & Whodunit'**
  String get discoveryThemeWhodunit;

  /// No description provided for @discoveryThemePsychologicalThriller.
  ///
  /// In en, this message translates to:
  /// **'Psychological Thrillers'**
  String get discoveryThemePsychologicalThriller;

  /// No description provided for @discoveryThemeSuperhero.
  ///
  /// In en, this message translates to:
  /// **'Superheroes & Comics'**
  String get discoveryThemeSuperhero;

  /// No description provided for @discoveryThemeZombiesApocalypse.
  ///
  /// In en, this message translates to:
  /// **'Zombies & Apocalypse'**
  String get discoveryThemeZombiesApocalypse;

  /// No description provided for @discoveryThemeSupernatural.
  ///
  /// In en, this message translates to:
  /// **'Ghosts & Supernatural'**
  String get discoveryThemeSupernatural;

  /// No description provided for @discoveryThemeMedievalFantasy.
  ///
  /// In en, this message translates to:
  /// **'Medieval & Sorcery'**
  String get discoveryThemeMedievalFantasy;

  /// No description provided for @discoveryThemeWar.
  ///
  /// In en, this message translates to:
  /// **'War & Military'**
  String get discoveryThemeWar;

  /// No description provided for @discoveryThemeAdrenalineAction.
  ///
  /// In en, this message translates to:
  /// **'Action & Adrenaline'**
  String get discoveryThemeAdrenalineAction;

  /// No description provided for @discoveryThemeComedy.
  ///
  /// In en, this message translates to:
  /// **'Feel-Good Comedy'**
  String get discoveryThemeComedy;

  /// No description provided for @discoveryThemeTearjerkerDrama.
  ///
  /// In en, this message translates to:
  /// **'Drama & Emotion'**
  String get discoveryThemeTearjerkerDrama;

  /// No description provided for @discoveryThemeSurvivalAdventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure & Survival'**
  String get discoveryThemeSurvivalAdventure;

  /// No description provided for @discoveryThemeFilmNoirMafia.
  ///
  /// In en, this message translates to:
  /// **'Film Noir & Mafia'**
  String get discoveryThemeFilmNoirMafia;

  /// No description provided for @discoveryModeForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get discoveryModeForYou;

  /// No description provided for @discoveryModeHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get discoveryModeHiddenGems;

  /// No description provided for @discoveryModeTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get discoveryModeTopRated;

  /// No description provided for @discoveryModeNewReleases.
  ///
  /// In en, this message translates to:
  /// **'New releases'**
  String get discoveryModeNewReleases;

  /// No description provided for @discoveryEpochAll.
  ///
  /// In en, this message translates to:
  /// **'All epochs'**
  String get discoveryEpochAll;

  /// No description provided for @discoveryEpoch2020s.
  ///
  /// In en, this message translates to:
  /// **'Current (2020s)'**
  String get discoveryEpoch2020s;

  /// No description provided for @discoveryEpoch2010s.
  ///
  /// In en, this message translates to:
  /// **'2010s'**
  String get discoveryEpoch2010s;

  /// No description provided for @discoveryEpoch2000s.
  ///
  /// In en, this message translates to:
  /// **'2000s'**
  String get discoveryEpoch2000s;

  /// No description provided for @discoveryEpoch80s90s.
  ///
  /// In en, this message translates to:
  /// **'80s & 90s'**
  String get discoveryEpoch80s90s;

  /// No description provided for @discoveryEpochClassics.
  ///
  /// In en, this message translates to:
  /// **'Classics (< 1980)'**
  String get discoveryEpochClassics;

  /// No description provided for @discoveryDurationAny.
  ///
  /// In en, this message translates to:
  /// **'Any runtime'**
  String get discoveryDurationAny;

  /// No description provided for @discoveryDurationShort.
  ///
  /// In en, this message translates to:
  /// **'Short movies (40 - 90 min)'**
  String get discoveryDurationShort;

  /// No description provided for @discoveryDurationStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (90 - 120 min)'**
  String get discoveryDurationStandard;

  /// No description provided for @discoveryDurationEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic (> 120 min)'**
  String get discoveryDurationEpic;

  /// No description provided for @discoveryDurationShortFilm.
  ///
  /// In en, this message translates to:
  /// **'Short films (< 40 min)'**
  String get discoveryDurationShortFilm;

  /// No description provided for @discoveryFilterByYourProviders.
  ///
  /// In en, this message translates to:
  /// **'Only available on your platforms'**
  String get discoveryFilterByYourProviders;

  /// No description provided for @noProvidersSelectedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select your platforms to see only titles available now.'**
  String get noProvidersSelectedPrompt;

  /// No description provided for @emptyWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty'**
  String get emptyWatchlistTitle;

  /// No description provided for @emptyWatchlistMessage.
  ///
  /// In en, this message translates to:
  /// **'Save the movies and TV shows you want to watch later.'**
  String get emptyWatchlistMessage;

  /// No description provided for @emptyWatchlistGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your watchlist and sync it across all your devices.'**
  String get emptyWatchlistGuestMessage;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'No titles or people matched your search. Check for typos or try different keywords.'**
  String get emptySearchMessage;

  /// No description provided for @emptyDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'No titles found'**
  String get emptyDiscoveryTitle;

  /// No description provided for @emptyDiscoveryMessage.
  ///
  /// In en, this message translates to:
  /// **'No titles match all the selected filters. Try adjusting or clearing some filters.'**
  String get emptyDiscoveryMessage;

  /// No description provided for @emptyRatesMessage.
  ///
  /// In en, this message translates to:
  /// **'Rate the movies and TV shows you\'ve watched to remember what you thought of them and get better recommendations.'**
  String get emptyRatesMessage;

  /// No description provided for @emptyFollowingGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect with the community'**
  String get emptyFollowingGuestTitle;

  /// No description provided for @emptyFollowingGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to follow other users, discover what they watch, and share ratings.'**
  String get emptyFollowingGuestMessage;

  /// No description provided for @existingTranslation.
  ///
  /// In en, this message translates to:
  /// **'Existing translation'**
  String get existingTranslation;

  /// No description provided for @otherTranslations.
  ///
  /// In en, this message translates to:
  /// **'Other translations ({count})'**
  String otherTranslations(Object count);

  /// No description provided for @aiPromptMissingLanguage.
  ///
  /// In en, this message translates to:
  /// **'No optimized prompt for {language} yet (using English).'**
  String aiPromptMissingLanguage(Object language);

  /// No description provided for @aiPromptRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get aiPromptRequestButton;

  /// No description provided for @aiPromptRequestSubject.
  ///
  /// In en, this message translates to:
  /// **'[MovieScout] AI translation prompt request: {language} ({code})'**
  String aiPromptRequestSubject(Object language, Object code);

  /// No description provided for @aiPromptRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Hi,\n\nI would like to request an optimized AI translation prompt for {language} ({code}).\n\nI would also be happy to collaborate on writing or reviewing the prompt in this language if needed.'**
  String aiPromptRequestBody(Object language, Object code);

  /// No description provided for @applyTranslationToTmdb.
  ///
  /// In en, this message translates to:
  /// **'Open on TMDb and fill'**
  String get applyTranslationToTmdb;

  /// No description provided for @tmdbEditPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit on TMDb'**
  String get tmdbEditPageTitle;

  /// No description provided for @tmdbInjectTranslation.
  ///
  /// In en, this message translates to:
  /// **'Fill fields'**
  String get tmdbInjectTranslation;

  /// No description provided for @tmdbEditLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to TMDb; fields will fill automatically once the edit page loads.'**
  String get tmdbEditLoginRequired;

  /// No description provided for @tmdbTranslationInjected.
  ///
  /// In en, this message translates to:
  /// **'Fields filled with translation. Review and save your changes on TMDb.'**
  String get tmdbTranslationInjected;

  /// No description provided for @tmdbFieldsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Edit fields were not detected here. Open the translation fields and tap Fill fields.'**
  String get tmdbFieldsNotFound;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session was closed unexpectedly. Please sign in again.'**
  String get sessionExpiredMessage;

  /// No description provided for @tmdbSaveTranslation.
  ///
  /// In en, this message translates to:
  /// **'Save on TMDb'**
  String get tmdbSaveTranslation;

  /// No description provided for @tmdbSaveButtonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Save button was not found on this page.'**
  String get tmdbSaveButtonNotFound;

  /// No description provided for @emptyNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get emptyNotificationsTitle;

  /// No description provided for @emptyNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see alerts here when titles from your watchlist become available or a new season airs.'**
  String get emptyNotificationsMessage;

  /// No description provided for @emptyRegionsFound.
  ///
  /// In en, this message translates to:
  /// **'No regions found'**
  String get emptyRegionsFound;

  /// No description provided for @emptyTranslationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No translations available'**
  String get emptyTranslationsTitle;

  /// No description provided for @emptyTranslationsMessage.
  ///
  /// In en, this message translates to:
  /// **'No translations were found for this title.'**
  String get emptyTranslationsMessage;

  /// No description provided for @emptyCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'No credits found'**
  String get emptyCreditsTitle;

  /// No description provided for @emptyCreditsMessage.
  ///
  /// In en, this message translates to:
  /// **'No movies or TV shows were found for this person in this section.'**
  String get emptyCreditsMessage;

  /// No description provided for @emptyPeopleFound.
  ///
  /// In en, this message translates to:
  /// **'No people found'**
  String get emptyPeopleFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @publicCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Public comment'**
  String get publicCommentTitle;

  /// No description provided for @privateCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Private comment'**
  String get privateCommentTitle;

  /// No description provided for @publicCommentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visible to everyone'**
  String get publicCommentSubtitle;

  /// No description provided for @privateCommentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only visible to you'**
  String get privateCommentSubtitle;

  /// No description provided for @publicCommentBadge.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get publicCommentBadge;

  /// No description provided for @privateCommentBadge.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privateCommentBadge;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. If you leave now, they will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @makeCommentPublic.
  ///
  /// In en, this message translates to:
  /// **'Make public'**
  String get makeCommentPublic;

  /// No description provided for @makeCommentPrivate.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get makeCommentPrivate;

  /// No description provided for @loginOrDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOrDivider;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddressLabel;

  /// No description provided for @emailAddressHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailAddressHint;

  /// No description provided for @emailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalidError;

  /// No description provided for @otpSendCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Get a code by email'**
  String get otpSendCodeButton;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCodeLabel;

  /// No description provided for @otpCodeSentMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent an 8-digit code to {email}.'**
  String otpCodeSentMessage(Object email);

  /// No description provided for @otpVerifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify and sign in'**
  String get otpVerifyButton;

  /// No description provided for @otpResendButton.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendButton;

  /// No description provided for @otpResendCooldown.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String otpResendCooldown(Object seconds);

  /// No description provided for @otpChangeEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get otpChangeEmailButton;

  /// No description provided for @otpInvalidCodeError.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid or has expired.'**
  String get otpInvalidCodeError;

  /// No description provided for @otpSendFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code. Please try again later.'**
  String get otpSendFailedError;

  /// No description provided for @otpRateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before trying again.'**
  String get otpRateLimitError;

  /// No description provided for @editUsernameTitle.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get editUsernameTitle;

  /// No description provided for @editUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'How other users will see you'**
  String get editUsernameHint;

  /// No description provided for @usernameInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid user name (max. 50 characters).'**
  String get usernameInvalidError;

  /// No description provided for @usernameUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'User name updated'**
  String get usernameUpdatedSuccess;

  /// No description provided for @usernameNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get usernameNotSet;

  /// No description provided for @otpEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Your MovieScout sign-in code: {code}'**
  String otpEmailSubject(Object code);

  /// No description provided for @otpEmailHeading.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpEmailHeading;

  /// No description provided for @otpEmailIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter this 8-digit code in MovieScout to sign in:'**
  String get otpEmailIntro;

  /// No description provided for @otpEmailExpiry.
  ///
  /// In en, this message translates to:
  /// **'This code will expire soon. If you didn\'t request this email, you can safely ignore it.'**
  String get otpEmailExpiry;

  /// No description provided for @otpEmailFooter.
  ///
  /// In en, this message translates to:
  /// **'The MovieScout team'**
  String get otpEmailFooter;

  /// No description provided for @otpEmailMadeIn.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ from Barcelona'**
  String get otpEmailMadeIn;

  /// No description provided for @avatarChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get avatarChangeButton;

  /// No description provided for @avatarRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get avatarRemoveButton;

  /// No description provided for @avatarUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get avatarUpdatedSuccess;

  /// No description provided for @avatarRemovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get avatarRemovedSuccess;

  /// No description provided for @avatarUploadError.
  ///
  /// In en, this message translates to:
  /// **'Could not update profile photo.'**
  String get avatarUploadError;

  /// No description provided for @avatarTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Image is too large (max. 200 KB after compression).'**
  String get avatarTooLargeError;

  /// No description provided for @avatarInvalidTypeError.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format. Use JPG, PNG, or WebP.'**
  String get avatarInvalidTypeError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ca',
        'de',
        'en',
        'es',
        'eu',
        'fr',
        'gl',
        'it',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'eu':
      return AppLocalizationsEu();
    case 'fr':
      return AppLocalizationsFr();
    case 'gl':
      return AppLocalizationsGl();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
