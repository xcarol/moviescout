// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Downloading Title Details';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Fetching data for titles ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Updating Providers';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Checking availability for titles ($progress/$total)...';
  }

  @override
  String get appTitle => 'MovieScout';

  @override
  String get catalan => 'Català';

  @override
  String get spanish => 'Español (España)';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get german => 'Deutsch';

  @override
  String get italian => 'Italiano';

  @override
  String get portugueseBr => 'Português (Brasil)';

  @override
  String get portuguesePt => 'Português (Portugal)';

  @override
  String get basque => 'Euskara';

  @override
  String get galician => 'Galego';

  @override
  String get selectLanguage => 'Select the language';

  @override
  String get messageEmptyLogin => 'Sign in to MovieScout';

  @override
  String get searchAiHint =>
      'Describe the movie or TV show you are looking for...';

  @override
  String get searchBarHint => 'Movies, TV shows, people...';

  @override
  String get searchAiTooltip => 'Smart Search (AI)';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchPerson => 'Search for somebody';

  @override
  String get gallery => 'Gallery';

  @override
  String get searchProvider => 'Search for a platform';

  @override
  String get trailer => 'Trailer';

  @override
  String get includeGenres => 'Include';

  @override
  String get excludeGenres => 'Exclude';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get back => 'Back';

  @override
  String get username => 'User name';

  @override
  String get anonymousUser => 'Anonymous user';

  @override
  String get loginTitle => 'Login';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get loginSuccess => 'Logged in succesfully.';

  @override
  String get loginFailed => 'Username or password incorrect.';

  @override
  String get logoutSuccess => 'Logged out succesfully.';

  @override
  String get loginToTmdb => 'Sign in to TMDb';

  @override
  String get completeLoginToTmdb => 'Complete sign in process';

  @override
  String get signInToWatchlist => 'User must be logged in to add titles.';

  @override
  String get tvShow => 'Tv show';

  @override
  String get movie => 'Movie';

  @override
  String get select => 'Select';

  @override
  String get imdbImport => 'IMDB Import';

  @override
  String get imdbImportHint => 'Select an IMDB export CSV file';

  @override
  String get imdbImportWatchlist => 'Import Watchlist';

  @override
  String get imdbImportRateslist => 'Import Rates';

  @override
  String get missingDescription => 'Missing description';

  @override
  String get flatrateProviders => 'Flatrate';

  @override
  String get rentProviders => 'Rent';

  @override
  String get buyProviders => 'Buy';

  @override
  String get freeProviders => 'Free';

  @override
  String get adsProviders => 'With ads';

  @override
  String get allTypes => 'Titles';

  @override
  String get movies => 'Movies';

  @override
  String get tvshows => 'Tv Shows';

  @override
  String get miniseries => 'Miniseries';

  @override
  String get collection => 'Collection';

  @override
  String get seeCollection => 'See collection';

  @override
  String get sortAlphabetically => 'Alphabetical';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortUserRating => 'Rating (Mine)';

  @override
  String get sortReleaseDate => 'Release date';

  @override
  String get sortRuntime => 'Runtime';

  @override
  String get sortDateRated => 'Rated date';

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortAddedOrder => 'Added date';

  @override
  String get genres => 'Genres';

  @override
  String get titles => 'Titles';

  @override
  String get rate_date => 'Rated date';

  @override
  String get your_rate => 'Your rating';

  @override
  String get reset_rate => 'Reset rating';

  @override
  String get emptyRates => 'You have not been rated any title yet.';

  @override
  String get seen => 'Seen';

  @override
  String get markAsSeen => 'Mark as seen';

  @override
  String get ratedOnly => 'Rated';

  @override
  String get seenOnly => 'Seen';

  @override
  String get followingOnly => 'Following';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Rated list';

  @override
  String get yes => 'Yes';

  @override
  String get cancel => 'Cancel';

  @override
  String get originaTitle => 'Original title';

  @override
  String get originalLanguage => 'Original language';

  @override
  String get originCountry => 'Country';

  @override
  String get defaultScheme => 'Default';

  @override
  String get about => 'About...';

  @override
  String get aboutDescription =>
      'MovieScout is your movie and TV series tracker powered by TMDB, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Visit project on ';

  @override
  String get apiDisclaimer =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String get privacyDisclaimerPrefix => 'Read the ';

  @override
  String get privacyDisclaimer => 'privacy policy';

  @override
  String get recommended => 'Recommended';

  @override
  String get providersTitle => 'Content platforms';

  @override
  String get providers => 'Platforms';

  @override
  String get filterByProviders => 'Only available';

  @override
  String get noProvidersAvailable => 'No platforms available';

  @override
  String get discoverlistTitle => 'Discover';

  @override
  String get notReleasedYet => 'Not release yet';

  @override
  String get unknownDuration => 'Runtime not specified.';

  @override
  String get cast => 'Cast';

  @override
  String get crew => 'Crew';

  @override
  String get seeThemAll => 'See them all';

  @override
  String get ratedCredits => 'Rated credits';

  @override
  String get birthDate => 'Birthdate';

  @override
  String get deathDate => 'Deathdate';

  @override
  String get placeOfBirth => 'Place of birth';

  @override
  String get years => 'Years';

  @override
  String get job => 'Job';

  @override
  String get department => 'Department';

  @override
  String get watchingNow => 'Watching now';

  @override
  String get pinLimitReached =>
      'You have reached the limit of 5 pinned titles.';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get notificationTitle => 'Now available!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title is now available on $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'New season!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'New season of $title available on $provider.';
  }

  @override
  String get selectRegion => 'Select region';

  @override
  String get searchRegion => 'Search region';

  @override
  String get regionAuto => 'Automatic detection (IP)';

  @override
  String get shareLink => 'Share';

  @override
  String get director => 'Director';

  @override
  String get creator => 'Creator';

  @override
  String get writer => 'Writer';

  @override
  String seasonsCount(Object count) {
    return '${count}seas';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsPermissionRequired =>
      'You need to allow notifications in the system settings.';

  @override
  String get notificationsPermissionDescription =>
      'To receive updates on movie availability and new seasons, you must enable notifications in your system settings.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get settings => 'Settings';

  @override
  String get errorMessageGeneric =>
      'An error occurred. Please try again later.';

  @override
  String get notificationsHistory => 'Last notifications';

  @override
  String get notifyCompleteSeason => 'Notify complete season';

  @override
  String get episodes => 'Episodes';

  @override
  String get selectSeason => 'See the seasons';

  @override
  String seasonLabel(Object count) {
    return 'Season $count';
  }

  @override
  String get notifyTitle => 'Notify new seasons';

  @override
  String get notifyMessage =>
      'Do you want to be notified when a new season airs?';

  @override
  String get no => 'No';

  @override
  String get none => 'None';

  @override
  String get results => 'Results';

  @override
  String inRoleContext(Object context) {
    return ' in $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episode $count';
  }

  @override
  String get edit => 'Edit';

  @override
  String get showEditContent => 'Show edit button';

  @override
  String get translations => 'Translations';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get close => 'Close';

  @override
  String get autoTranslation => 'Automatic Translation';

  @override
  String get originalText => 'Original Text';

  @override
  String get addToHomeScreen => 'Add to Home Screen';

  @override
  String get shortcutFailed => 'Failed to add shortcut';

  @override
  String get rate => 'Rate';

  @override
  String get watchOn => 'More information';

  @override
  String get status => 'Status';

  @override
  String get enableAiTranslation => 'AI';

  @override
  String get aiSettingsTitle => 'Artificial Intelligence';

  @override
  String get aiSettingsSubtitle => 'Smart search and AI features';

  @override
  String get aiProviderLabel => 'AI Provider';

  @override
  String get aiGoogleSettingsDescription =>
      'AI features allow you to find movies and TV shows based on natural language descriptions and more smart tools. To use them at no cost, you can get a free API key at Google AI Studio (no credit card required).';

  @override
  String get aiGoogleGetApiKeyButton => 'Get API key at Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Google AI Studio API Key';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'e.g. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Are you sure you want to delete the Google AI Studio API key from this device?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'AI features allow you to find movies and TV shows based on natural language descriptions and more smart tools. To use them, you can get a free API key at OpenRouter (no credit card required).';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Get API key at OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'OpenRouter API Key';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Save key';

  @override
  String get aiDeleteKeyButton => 'Delete';

  @override
  String get aiKeySaved => 'API key saved successfully';

  @override
  String get aiKeyCleared => 'API key deleted';

  @override
  String get aiStatusNotConfigured => 'API key not configured';

  @override
  String get aiModelLabel => 'AI Model';

  @override
  String get aiModelHelper =>
      'Select the model to use for searches and translations. Free models do not consume credits.';

  @override
  String get aiThinkingLabel => 'Thinking level';

  @override
  String get aiThinkingHelper =>
      'Controls the model\'s reasoning depth. Higher levels improve quality but may take longer.';

  @override
  String get aiThinkingLow => 'Low';

  @override
  String get aiThinkingMedium => 'Medium';

  @override
  String get aiThinkingHigh => 'High';

  @override
  String get aiOpenRouterModelFreeLabel => 'Free (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automatic (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Custom model...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'e.g. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Delete';

  @override
  String get aiDeleteConfirmTitle => 'Delete API Key';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Are you sure you want to delete the API key? Note that OpenRouter does not allow viewing the key once created and you will need to generate a new one if you do not have it saved.';

  @override
  String get searchTimeout =>
      'The search took too long to respond. Please try again.';

  @override
  String get aiSearchTimeout =>
      'The AI search timed out. Try using a less specific or shorter description.';

  @override
  String get aiSearchError =>
      'An error occurred during AI search. Please try again.';

  @override
  String get aiTranslationTimeout =>
      'AI translation took too long to respond. Please try again later or switch models.';

  @override
  String get aiTranslationError =>
      'An error occurred during AI translation. Please try again.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'API rate limit exceeded. Please wait $seconds seconds before trying again.';
  }

  @override
  String get aiRateLimitGeneric =>
      'API rate limit exceeded. Please wait a moment before trying again.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get loginSubtitle =>
      'Sign in to save and sync your lists and ratings.';

  @override
  String get googleSignInButton => 'Continue with Google';

  @override
  String get tmdbAccount => 'TMDb Account';

  @override
  String get tmdbImport => 'TMDb Import';

  @override
  String get tmdbImportScreenTitle => 'TMDb Import';

  @override
  String get tmdbImportScreenHeader => 'Import your TMDb data';

  @override
  String get tmdbImportScreenBody =>
      'You can import your watchlist and ratings from your TMDb account into your MovieScout account. You will need to log in to TMDb. Once the import is complete, your TMDb session will be automatically closed.';

  @override
  String get tmdbImportStartButton => 'Start Import';

  @override
  String get tmdbImportSuccess => 'Data imported successfully!';

  @override
  String get tmdbImportDownloadingWatchlist => 'Downloading watchlist...';

  @override
  String get tmdbImportDownloadingRateslist => 'Downloading ratings...';

  @override
  String get tmdbImportDownloadingEpisodes => 'Downloading rated episodes...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count titles in watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count rated titles';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count rated episodes';
  }

  @override
  String get tmdbImportUploadTitle => 'Sync with account';

  @override
  String get tmdbImportUploading => 'Uploading to your account...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count items uploaded to your account';
  }

  @override
  String get tmdbImportError => 'Error importing data';

  @override
  String get tmdbImportConsentText =>
      'The import will securely add your TMDb lists and ratings to your MovieScout account.';

  @override
  String get loginConsentText =>
      'By signing in, you agree to store your data on MovieScout\'s servers for cross-device synchronization, according to our ';

  @override
  String get termsOfService => 'terms of service';

  @override
  String get andThe => ' and the ';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete account';

  @override
  String get deleteAccountConfirmMessage =>
      'Are you sure you want to delete your account? This action is irreversible and will permanently delete all your lists and data.';

  @override
  String get deleteAccountSuccess =>
      'Your account has been deleted successfully';

  @override
  String get deleteAccountError => 'Error deleting account';

  @override
  String get comments => 'Comments';

  @override
  String get addComment => 'Add comment';

  @override
  String get editComment => 'Edit comment';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get signInToComment => 'Sign in to add a comment';

  @override
  String get deleteCommentConfirm =>
      'Are you sure you want to delete your comment?';

  @override
  String get save => 'Save';

  @override
  String get you => 'You';

  @override
  String get followingTab => 'Following';

  @override
  String get users => 'Users';

  @override
  String get user => 'User';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get unfollow => 'Unfollow';

  @override
  String get latestRatedTitles => 'Latest rated titles';

  @override
  String get emptyFollowingList => 'You are not following any users yet.';

  @override
  String get emptyFollowingSearchHint =>
      'Search for users to follow them and see their activity.';

  @override
  String get searchUsers => 'Search users';

  @override
  String get searchUsersPlaceholder => 'Search for a user...';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get networkErrorMessage =>
      'Unable to connect to the server. Please check your internet connection.';

  @override
  String get publicProfileTitle => 'Public profile';

  @override
  String get publicProfileSubtitle =>
      'Enable your public profile to share what you watch with the community';

  @override
  String get privateProfileMessage => 'This profile is private';

  @override
  String get enablePublicProfileBanner =>
      'Enable your public profile to share what you watch with the community. It can be disabled from settings.';

  @override
  String get enablePublicProfileButton => 'Enable public profile';

  @override
  String get noWatchingNowTitles => 'Not watching any title right now';

  @override
  String get noRatedTitles => 'No rated titles';

  @override
  String get communityTabTitle => 'Community tab';

  @override
  String get communityTabSubtitle =>
      'Show the community tab in the navigation bar';

  @override
  String get emptyFollowingCommunityHint =>
      'You can hide this tab from settings if you do not use it.';

  @override
  String get shareAppCommunityPrompt =>
      'Share MovieScout with your acquaintances and start creating your community.';

  @override
  String get shareAppButton => 'Share MovieScout';

  @override
  String get shareAppMessage =>
      'Join MovieScout to discover and share movies and series!';

  @override
  String get shareAppGooglePlay => 'Install on Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionCommunity => 'Community';

  @override
  String get settingsSectionTools => 'Tools & Features';

  @override
  String get settingsSectionData => 'Data & Import';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Availability alerts active';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Availability alerts disabled';

  @override
  String get settingsNotifySeasonComplete =>
      'Notifies when full season is available';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Notifies only on first episode premiere';

  @override
  String settingsProvidersCount(Object count) {
    return '$count platforms selected';
  }

  @override
  String get settingsProvidersNone => 'No platforms selected';

  @override
  String get settingsAiConfigured => 'API key configured';

  @override
  String get settingsAiNotConfigured => 'No API key configured';

  @override
  String get settingsProfilePublic => 'Visible to community';

  @override
  String get settingsProfilePrivate => 'Private profile';

  @override
  String get settingsCommunityVisible => 'Visible in navigation bar';

  @override
  String get settingsCommunityHidden => 'Hidden';

  @override
  String get settingsEditVisible => 'Visible on title details';

  @override
  String get settingsEditHidden => 'Hidden';

  @override
  String get settingsImdbSubtitle => 'CSV file (watchlist and ratings)';

  @override
  String get settingsTmdbSubtitle => 'Watchlist and ratings';

  @override
  String get settingsDeleteAccountSubtitle => 'Irreversible action';

  @override
  String get understood => 'Understood';

  @override
  String get settingsInfoProvidersTitle => 'Content Platforms';

  @override
  String get settingsInfoProvidersIntro =>
      'How does MovieScout use your platforms?';

  @override
  String get settingsInfoProvidersItem1Title => 'Availability alerts';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout periodically updates each title in your watchlist from TMDb (with streaming data from JustWatch) to detect where it is showing. If it matches any platform selected here, you get notified.';

  @override
  String get settingsInfoProvidersItem2Title => 'Search and list filters';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filter the catalog quickly to see only what you can watch with your active subscriptions.';

  @override
  String get settingsInfoProvidersItem3Title => 'Regional catalog';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'Platform availability adapts automatically to your selected region in settings.';

  @override
  String get settingsInfoNotificationsTitle => 'How Notifications Work';

  @override
  String get settingsInfoNotificationsIntro => 'Automatic availability alerts';

  @override
  String get settingsInfoNotificationsItem1Title => 'Watchlist releases';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Get notified when a title from your watchlist becomes available on your chosen platforms.';

  @override
  String get settingsInfoNotificationsItem2Title => 'New series seasons';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'By default you are alerted on the first episode. If complete season is enabled, alerts wait until the full season airs.';

  @override
  String get settingsInfoNotificationsItem3Title => 'Background checks';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout checks for updates quietly in the background without draining your battery.';

  @override
  String get settingsInfoAiTitle => 'Artificial Intelligence';

  @override
  String get settingsInfoAiIntro => 'Enhancements in translation and search';

  @override
  String get settingsInfoAiItem1Title => 'Contextual translations';

  @override
  String get settingsInfoAiItem1Desc =>
      'Generates natural synopses and title translations adapted to cinematic context when not available in your language.';

  @override
  String get settingsInfoAiItem2Title => 'Smart search';

  @override
  String get settingsInfoAiItem2Desc =>
      'Find movies by describing scenes, plot points, or themes even if you do not recall the title.';

  @override
  String get settingsInfoAiItem3Title => 'Secure API key';

  @override
  String get settingsInfoAiItem3Desc =>
      'Your API key is stored securely on your device and only used for your direct requests.';

  @override
  String get settingsInfoAiNote =>
      'Important: Free AI models may experience slower response times or temporary rate limits.';

  @override
  String get settingsInfoProfileTitle => 'Public Profile & Community';

  @override
  String get settingsInfoProfileIntro => 'The social side of MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Share your activity';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Allow others to find your profile, follow you, and see what you are watching and your ratings.';

  @override
  String get settingsInfoProfileItem2Title => 'Full privacy control';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Switch to private mode anytime. Only public titles and ratings are shared, never personal data or keys.';

  @override
  String get settingsInfoProfileItem3Title => 'Community tab';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Show or hide the community tab in the bottom bar based on your preference.';

  @override
  String get settingsInfoEditTitle => 'Collaboration and Editing on TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Help grow the open database and improve movie information.';

  @override
  String get settingsInfoEditItem1Title => 'Direct access from title details';

  @override
  String get settingsInfoEditItem1Desc =>
      'Displays a pencil icon on movie and series details to quickly open their editing page on TMDb.';

  @override
  String get settingsInfoEditItem2Title => 'Community and open data';

  @override
  String get settingsInfoEditItem2Desc =>
      'All MovieScout information comes from The Movie Database (TMDb), a collaborative project maintained by the community.';

  @override
  String get settingsInfoEditItem3Title =>
      'Content and translation improvements';

  @override
  String get settingsInfoEditItem3Desc =>
      'You can add or correct titles, overviews, and details in any language for the entire community to enjoy.';

  @override
  String get settingsInfoEditNote =>
      'To edit content on TMDb, you only need to sign in with a free account at themoviedb.org.';

  @override
  String get spanishLatam => 'Español (Latinoamérica)';

  @override
  String get discoveryResetFilters => 'Reset filters';

  @override
  String get discoveryThemeAny => 'Any';

  @override
  String get discoveryThemeSpace => 'Space & Universe';

  @override
  String get discoveryThemeTimeTravel => 'Time Travel & Multiverse';

  @override
  String get discoveryThemeDystopiaAi => 'Dystopia, AI & Cyberpunk';

  @override
  String get discoveryThemeHeist => 'Heists & Scams';

  @override
  String get discoveryThemeWhodunit => 'Mystery & Whodunit';

  @override
  String get discoveryThemePsychologicalThriller => 'Psychological Thrillers';

  @override
  String get discoveryThemeSuperhero => 'Superheroes & Comics';

  @override
  String get discoveryThemeZombiesApocalypse => 'Zombies & Apocalypse';

  @override
  String get discoveryThemeSupernatural => 'Ghosts & Supernatural';

  @override
  String get discoveryThemeMedievalFantasy => 'Medieval & Sorcery';

  @override
  String get discoveryThemeWar => 'War & Military';

  @override
  String get discoveryThemeAdrenalineAction => 'Action & Adrenaline';

  @override
  String get discoveryThemeComedy => 'Feel-Good Comedy';

  @override
  String get discoveryThemeTearjerkerDrama => 'Drama & Emotion';

  @override
  String get discoveryThemeSurvivalAdventure => 'Adventure & Survival';

  @override
  String get discoveryThemeFilmNoirMafia => 'Film Noir & Mafia';

  @override
  String get discoveryModeForYou => 'For you';

  @override
  String get discoveryModeHiddenGems => 'Hidden gems';

  @override
  String get discoveryModeTopRated => 'Top rated';

  @override
  String get discoveryModeNewReleases => 'New releases';

  @override
  String get discoveryEpochAll => 'All epochs';

  @override
  String get discoveryEpoch2020s => 'Current (2020s)';

  @override
  String get discoveryEpoch2010s => '2010s';

  @override
  String get discoveryEpoch2000s => '2000s';

  @override
  String get discoveryEpoch80s90s => '80s & 90s';

  @override
  String get discoveryEpochClassics => 'Classics (< 1980)';

  @override
  String get discoveryDurationAny => 'Any runtime';

  @override
  String get discoveryDurationShort => 'Short movies (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Short films (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Only available on your platforms';

  @override
  String get noProvidersSelectedPrompt =>
      'Select your platforms to see only titles available now.';

  @override
  String get emptyWatchlistTitle => 'Your watchlist is empty';

  @override
  String get emptyWatchlistMessage =>
      'Save the movies and TV shows you want to watch later.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Sign in to save your watchlist and sync it across all your devices.';

  @override
  String get emptySearchTitle => 'No results found';

  @override
  String get emptySearchMessage =>
      'No titles or people matched your search. Check for typos or try different keywords.';

  @override
  String get emptyDiscoveryTitle => 'No titles found';

  @override
  String get emptyDiscoveryMessage =>
      'No titles match all the selected filters. Try adjusting or clearing some filters.';

  @override
  String get emptyRatesMessage =>
      'Rate the movies and TV shows you\'ve watched to remember what you thought of them and get better recommendations.';

  @override
  String get emptyFollowingGuestTitle => 'Connect with the community';

  @override
  String get emptyFollowingGuestMessage =>
      'Sign in to follow other users, discover what they watch, and share ratings.';

  @override
  String get existingTranslation => 'Existing translation';

  @override
  String otherTranslations(Object count) {
    return 'Other translations ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'No optimized prompt for $language yet (using English).';
  }

  @override
  String get aiPromptRequestButton => 'Request';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] AI translation prompt request: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Hi,\n\nI would like to request an optimized AI translation prompt for $language ($code).\n\nI would also be happy to collaborate on writing or reviewing the prompt in this language if needed.';
  }

  @override
  String get applyTranslationToTmdb => 'Open on TMDb and fill';

  @override
  String get tmdbEditPageTitle => 'Edit on TMDb';

  @override
  String get tmdbInjectTranslation => 'Fill fields';

  @override
  String get tmdbEditLoginRequired =>
      'Sign in to TMDb; fields will fill automatically once the edit page loads.';

  @override
  String get tmdbTranslationInjected =>
      'Fields filled with translation. Review and save your changes on TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Edit fields were not detected here. Open the translation fields and tap Fill fields.';

  @override
  String get sessionExpiredMessage =>
      'Your session was closed unexpectedly. Please sign in again.';

  @override
  String get tmdbSaveTranslation => 'Save on TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Save button was not found on this page.';

  @override
  String get emptyNotificationsTitle => 'No notifications yet';

  @override
  String get emptyNotificationsMessage =>
      'You\'ll see alerts here when titles from your watchlist become available or a new season airs.';

  @override
  String get emptyRegionsFound => 'No regions found';

  @override
  String get emptyTranslationsTitle => 'No translations available';

  @override
  String get emptyTranslationsMessage =>
      'No translations were found for this title.';

  @override
  String get emptyCreditsTitle => 'No credits found';

  @override
  String get emptyCreditsMessage =>
      'No movies or TV shows were found for this person in this section.';

  @override
  String get emptyPeopleFound => 'No people found';

  @override
  String get retry => 'Retry';

  @override
  String get publicCommentTitle => 'Public comment';

  @override
  String get privateCommentTitle => 'Private comment';

  @override
  String get publicCommentSubtitle => 'Visible to everyone';

  @override
  String get privateCommentSubtitle => 'Only visible to you';

  @override
  String get publicCommentBadge => 'Public';

  @override
  String get privateCommentBadge => 'Private';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage =>
      'You have unsaved changes. If you leave now, they will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get makeCommentPublic => 'Make public';

  @override
  String get makeCommentPrivate => 'Make private';

  @override
  String get loginOrDivider => 'or';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get emailAddressHint => 'name@example.com';

  @override
  String get emailInvalidError => 'Enter a valid email address.';

  @override
  String get otpSendCodeButton => 'Get a code by email';

  @override
  String get otpCodeLabel => 'Verification code';

  @override
  String otpCodeSentMessage(Object email) {
    return 'We sent an 8-digit code to $email.';
  }

  @override
  String get otpVerifyButton => 'Verify and sign in';

  @override
  String get otpResendButton => 'Resend code';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get otpChangeEmailButton => 'Change email';

  @override
  String get otpInvalidCodeError => 'The code is invalid or has expired.';

  @override
  String get otpSendFailedError =>
      'Could not send the code. Please try again later.';

  @override
  String get otpRateLimitError =>
      'Too many attempts. Please wait before trying again.';

  @override
  String get editUsernameTitle => 'User name';

  @override
  String get editUsernameHint => 'How other users will see you';

  @override
  String get usernameInvalidError =>
      'Enter a valid user name (max. 50 characters).';

  @override
  String get usernameUpdatedSuccess => 'User name updated';

  @override
  String get usernameNotSet => 'Not set';

  @override
  String otpEmailSubject(Object code) {
    return 'Your MovieScout sign-in code: $code';
  }

  @override
  String get otpEmailHeading => 'Verification code';

  @override
  String get otpEmailIntro =>
      'Enter this 8-digit code in MovieScout to sign in:';

  @override
  String get otpEmailExpiry =>
      'This code will expire soon. If you didn\'t request this email, you can safely ignore it.';

  @override
  String get otpEmailFooter => 'The MovieScout team';

  @override
  String get otpEmailMadeIn => 'Made with ❤️ from Barcelona';

  @override
  String get avatarChangeButton => 'Change photo';

  @override
  String get avatarRemoveButton => 'Remove photo';

  @override
  String get avatarUpdatedSuccess => 'Profile photo updated';

  @override
  String get avatarRemovedSuccess => 'Profile photo removed';

  @override
  String get avatarUploadError => 'Could not update profile photo.';

  @override
  String get avatarTooLargeError =>
      'Image is too large (max. 200 KB after compression).';

  @override
  String get avatarInvalidTypeError =>
      'Unsupported image format. Use JPG, PNG, or WebP.';
}
