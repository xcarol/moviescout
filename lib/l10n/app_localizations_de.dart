// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get notificationDownloadingTitle =>
      'Titeldetails werden heruntergeladen';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Daten für Titel werden geladen ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders =>
      'Streaming-Dienste werden aktualisiert';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Verfügbarkeit wird geprüft ($progress/$total)...';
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
  String get selectLanguage => 'Sprache auswählen';

  @override
  String get messageEmptyLogin => 'Bei MovieScout anmelden';

  @override
  String get searchAiHint =>
      'Beschreibe den Film oder die Serie, die du suchst...';

  @override
  String get searchBarHint => 'Filme, Serien, Personen...';

  @override
  String get searchAiTooltip => 'Smarte Suche (KI)';

  @override
  String get searchTitle => 'Suchen';

  @override
  String get searchPerson => 'Nach einer Person suchen';

  @override
  String get gallery => 'Galerie';

  @override
  String get searchProvider => 'Streaming-Plattform suchen';

  @override
  String get trailer => 'Trailer';

  @override
  String get includeGenres => 'Einschließen';

  @override
  String get excludeGenres => 'Ausschließen';

  @override
  String get pressBackAgainToExit => 'Erneut drücken zum Beenden';

  @override
  String get back => 'Zurück';

  @override
  String get username => 'Benutzername';

  @override
  String get anonymousUser => 'Anonymer Benutzer';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get login => 'Anmelden';

  @override
  String get logout => 'Abmelden';

  @override
  String get loginSuccess => 'Erfolgreich angemeldet.';

  @override
  String get loginFailed => 'Benutzername oder Passwort falsch.';

  @override
  String get logoutSuccess => 'Erfolgreich abgemeldet.';

  @override
  String get loginToTmdb => 'Bei TMDb anmelden';

  @override
  String get completeLoginToTmdb => 'Anmeldevorgang abschließen';

  @override
  String get signInToWatchlist =>
      'Du musst angemeldet sein, um Titel hinzuzufügen.';

  @override
  String get tvShow => 'Serie';

  @override
  String get movie => 'Film';

  @override
  String get select => 'Auswählen';

  @override
  String get imdbImport => 'IMDb-Import';

  @override
  String get imdbImportHint => 'Wähle eine IMDb-CSV-Exportdatei';

  @override
  String get imdbImportWatchlist => 'Watchlist importieren';

  @override
  String get imdbImportRateslist => 'Bewertungen importieren';

  @override
  String get missingDescription => 'Keine Beschreibung verfügbar';

  @override
  String get flatrateProviders => 'Flatrate';

  @override
  String get rentProviders => 'Leihen';

  @override
  String get buyProviders => 'Kaufen';

  @override
  String get freeProviders => 'Kostenlos';

  @override
  String get adsProviders => 'Mit Werbung';

  @override
  String get allTypes => 'Titel';

  @override
  String get movies => 'Filme';

  @override
  String get tvshows => 'Serien';

  @override
  String get miniseries => 'Miniserien';

  @override
  String get collection => 'Filmreihe';

  @override
  String get seeCollection => 'Filmreihe ansehen';

  @override
  String get sortAlphabetically => 'Alphabetisch';

  @override
  String get sortRating => 'Bewertung';

  @override
  String get sortUserRating => 'Meine Bewertung';

  @override
  String get sortReleaseDate => 'Veröffentlichungsdatum';

  @override
  String get sortRuntime => 'Laufzeit';

  @override
  String get sortDateRated => 'Bewertungsdatum';

  @override
  String get sortRelevance => 'Relevanz';

  @override
  String get sortAddedOrder => 'Hinzugefügt am';

  @override
  String get genres => 'Genres';

  @override
  String get titles => 'Titel';

  @override
  String get rate_date => 'Bewertungsdatum';

  @override
  String get your_rate => 'Deine Bewertung';

  @override
  String get reset_rate => 'Bewertung löschen';

  @override
  String get emptyRates => 'Du hast noch keine Titel bewertet.';

  @override
  String get seen => 'Gesehen';

  @override
  String get markAsSeen => 'Als gesehen markieren';

  @override
  String get ratedOnly => 'Bewertet';

  @override
  String get seenOnly => 'Gesehen';

  @override
  String get followingOnly => 'Gefolgt';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Bewertungsliste';

  @override
  String get yes => 'Ja';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get originaTitle => 'Originaltitel';

  @override
  String get originalLanguage => 'Originalsprache';

  @override
  String get originCountry => 'Land';

  @override
  String get defaultScheme => 'Standard';

  @override
  String get about => 'Über...';

  @override
  String get aboutDescription =>
      'MovieScout ist dein Film- und Serientracker, unterstützt von TMDb, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Projekt ansehen auf ';

  @override
  String get apiDisclaimer =>
      'Dieses Produkt nutzt die TMDb-API, wird jedoch nicht von TMDb unterstützt oder zertifiziert.';

  @override
  String get privacyDisclaimerPrefix => 'Lies die ';

  @override
  String get privacyDisclaimer => 'Datenschutzrichtlinie';

  @override
  String get recommended => 'Empfohlen';

  @override
  String get providersTitle => 'Streaming-Dienste';

  @override
  String get providers => 'Streaming-Dienste';

  @override
  String get filterByProviders => 'Nur verfügbare';

  @override
  String get noProvidersAvailable => 'Keine Streaming-Dienste verfügbar';

  @override
  String get discoverlistTitle => 'Entdecken';

  @override
  String get notReleasedYet => 'Noch nicht veröffentlicht';

  @override
  String get unknownDuration => 'Laufzeit nicht angegeben.';

  @override
  String get cast => 'Besetzung';

  @override
  String get crew => 'Stab';

  @override
  String get seeThemAll => 'Alle anzeigen';

  @override
  String get ratedCredits => 'Bewertete Titel';

  @override
  String get birthDate => 'Geburtsdatum';

  @override
  String get deathDate => 'Sterbedatum';

  @override
  String get placeOfBirth => 'Geburtsort';

  @override
  String get years => 'Jahre';

  @override
  String get job => 'Beruf';

  @override
  String get department => 'Abteilung';

  @override
  String get watchingNow => 'Wird gerade geschaut';

  @override
  String get pinLimitReached =>
      'Du hast das Limit von 5 angehefteten Titeln erreicht.';

  @override
  String get pin => 'Anheften';

  @override
  String get unpin => 'Lösen';

  @override
  String get notificationTitle => 'Jetzt verfügbar!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title ist jetzt auf $provider verfügbar.';
  }

  @override
  String get notificationNewSeasonTitle => 'Neue Staffel!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Neue Staffel von $title auf $provider verfügbar.';
  }

  @override
  String get selectRegion => 'Region auswählen';

  @override
  String get searchRegion => 'Region suchen';

  @override
  String get regionAuto => 'Automatische Erkennung (IP)';

  @override
  String get shareLink => 'Teilen';

  @override
  String get director => 'Regisseur';

  @override
  String get creator => 'Schöpfer';

  @override
  String get writer => 'Autor';

  @override
  String seasonsCount(Object count) {
    return '$count St.';
  }

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationsPermissionRequired =>
      'Du musst Benachrichtigungen in den Systemeinstellungen erlauben.';

  @override
  String get notificationsPermissionDescription =>
      'Um Updates zu Filmverfügbarkeiten und neuen Staffeln zu erhalten, aktiviere Benachrichtigungen.';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get errorMessageGeneric =>
      'Ein Fehler ist aufgetreten. Bitte versuche es später erneut.';

  @override
  String get notificationsHistory => 'Letzte Benachrichtigungen';

  @override
  String get notifyCompleteSeason => 'Komplette Staffel melden';

  @override
  String get episodes => 'Episoden';

  @override
  String get selectSeason => 'Staffeln anzeigen';

  @override
  String seasonLabel(Object count) {
    return 'Staffel $count';
  }

  @override
  String get notifyTitle => 'Neue Staffeln melden';

  @override
  String get notifyMessage =>
      'Möchtest du benachrichtigt werden, wenn eine neue Staffel ausgestrahlt wird?';

  @override
  String get no => 'Nein';

  @override
  String get none => 'Keine';

  @override
  String get results => 'Ergebnisse';

  @override
  String inRoleContext(Object context) {
    return ' in $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episode $count';
  }

  @override
  String get edit => 'Bearbeiten';

  @override
  String get showEditContent => 'Bearbeiten-Button anzeigen';

  @override
  String get translations => 'Übersetzungen';

  @override
  String get copiedToClipboard => 'In Zwischenablage kopiert';

  @override
  String get close => 'Schließen';

  @override
  String get autoTranslation => 'Automatische Übersetzung';

  @override
  String get originalText => 'Originaltext';

  @override
  String get addToHomeScreen => 'Zum Startbildschirm hinzufügen';

  @override
  String get shortcutFailed => 'Verknüpfung konnte nicht hinzugefügt werden';

  @override
  String get rate => 'Bewerten';

  @override
  String get watchOn => 'Weitere Informationen';

  @override
  String get status => 'Status';

  @override
  String get enableAiTranslation => 'KI';

  @override
  String get aiSettingsTitle => 'Künstliche Intelligenz';

  @override
  String get aiSettingsSubtitle => 'Smarte Suche und KI-Funktionen';

  @override
  String get aiProviderLabel => 'KI-Anbieter';

  @override
  String get aiGoogleSettingsDescription =>
      'KI ermöglicht das Finden von Filmen anhand natürlicher Beschreibungen. Um sie kostenlos zu nutzen, hole dir einen kostenlosen API-Schlüssel bei Google AI Studio (keine Kreditkarte erforderlich).';

  @override
  String get aiGoogleGetApiKeyButton => 'Schlüssel bei Google AI Studio holen';

  @override
  String get aiGoogleApiKeyLabel => 'Google AI Studio-API-Schlüssel';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'z.B. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Möchtest du den Google AI Studio-API-Schlüssel wirklich von diesem Gerät löschen?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'KI ermöglicht das Finden von Filmen anhand natürlicher Beschreibungen. Hole dir einen kostenlosen API-Schlüssel bei OpenRouter.';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Schlüssel bei OpenRouter holen';

  @override
  String get aiOpenRouterApiKeyLabel => 'OpenRouter-API-Schlüssel';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Schlüssel speichern';

  @override
  String get aiDeleteKeyButton => 'Löschen';

  @override
  String get aiKeySaved => 'API-Schlüssel erfolgreich gespeichert';

  @override
  String get aiKeyCleared => 'API-Schlüssel gelöscht';

  @override
  String get aiStatusNotConfigured => 'API-Schlüssel nicht konfiguriert';

  @override
  String get aiModelLabel => 'KI-Modell';

  @override
  String get aiModelHelper =>
      'Wählen Sie das Modell für Suchanfragen und Übersetzungen. Kostenlose Modelle verbrauchen kein Guthaben.';

  @override
  String get aiThinkingLabel => 'Denkstufe';

  @override
  String get aiThinkingHelper =>
      'Steuert die Denktiefe des Modells. Höhere Stufen verbessern die Qualität, können aber länger dauern.';

  @override
  String get aiThinkingLow => 'Niedrig';

  @override
  String get aiThinkingMedium => 'Mittel';

  @override
  String get aiThinkingHigh => 'Hoch';

  @override
  String get aiOpenRouterModelFreeLabel => 'Kostenlos (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automatisch (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Benutzerdefiniertes Modell...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'z.B. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Löschen';

  @override
  String get aiDeleteConfirmTitle => 'API-Schlüssel löschen';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Möchtest du den API-Schlüssel wirklich löschen? OpenRouter zeigt ihn nach der Erstellung nicht mehr an.';

  @override
  String get searchTimeout =>
      'Die Suche hat zu lange gedauert. Bitte versuche es erneut.';

  @override
  String get aiSearchTimeout =>
      'Zeitüberschreitung bei der KI-Suche. Versuche eine kürzere Beschreibung.';

  @override
  String get aiSearchError => 'Ein Fehler ist bei der KI-Suche aufgetreten.';

  @override
  String get aiTranslationTimeout =>
      'Die KI-Übersetzung hat zu lange gedauert. Bitte versuche es später erneut oder wechsle das Modell.';

  @override
  String get aiTranslationError =>
      'Ein Fehler ist bei der KI-Übersetzung aufgetreten. Bitte versuche es erneut.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'API-Limit erreicht. Bitte warte $seconds Sekunden.';
  }

  @override
  String get aiRateLimitGeneric =>
      'API-Limit erreicht. Bitte warte einen Moment.';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get loginSubtitle =>
      'Melde dich an, um deine Listen und Bewertungen zu speichern und zu synchronisieren.';

  @override
  String get googleSignInButton => 'Mit Google fortfahren';

  @override
  String get tmdbAccount => 'TMDb-Konto';

  @override
  String get tmdbImport => 'TMDb-Import';

  @override
  String get tmdbImportScreenTitle => 'TMDb-Import';

  @override
  String get tmdbImportScreenHeader => 'Importiere deine TMDb-Daten';

  @override
  String get tmdbImportScreenBody =>
      'Du kannst deine Watchlist und Bewertungen von TMDb importieren. Melde dich bei TMDb an, um fortzufahren.';

  @override
  String get tmdbImportStartButton => 'Import starten';

  @override
  String get tmdbImportSuccess => 'Daten erfolgreich importiert!';

  @override
  String get tmdbImportDownloadingWatchlist => 'Watchlist wird geladen...';

  @override
  String get tmdbImportDownloadingRateslist => 'Bewertungen werden geladen...';

  @override
  String get tmdbImportDownloadingEpisodes =>
      'Bewertete Episoden werden geladen...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count Titel in der Watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count bewertete Titel';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count bewertete Episoden';
  }

  @override
  String get tmdbImportUploadTitle => 'Mit Konto synchronisieren';

  @override
  String get tmdbImportUploading => 'Wird auf dein Konto hochgeladen...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count Elemente mit deinem Konto synchronisiert';
  }

  @override
  String get tmdbImportError => 'Fehler beim Importieren der Daten';

  @override
  String get tmdbImportConsentText =>
      'Der Import fügt deine TMDb-Listen sicher zu deinem MovieScout-Konto hinzu.';

  @override
  String get loginConsentText =>
      'Mit der Anmeldung stimmst du der Speicherung auf MovieScout-Servern zu, gemäß unserer ';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get andThe => ' und der ';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountConfirmTitle => 'Konto löschen';

  @override
  String get deleteAccountConfirmMessage =>
      'Möchtest du dein Konto wirklich löschen? Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountSuccess => 'Dein Konto wurde erfolgreich gelöscht';

  @override
  String get deleteAccountError => 'Fehler beim Löschen des Kontos';

  @override
  String get comments => 'Kommentare';

  @override
  String get addComment => 'Kommentar hinzufügen';

  @override
  String get editComment => 'Kommentar bearbeiten';

  @override
  String get deleteComment => 'Kommentar löschen';

  @override
  String get writeComment => 'Schreibe einen Kommentar...';

  @override
  String get noCommentsYet => 'Noch keine Kommentare';

  @override
  String get signInToComment =>
      'Du musst angemeldet sein, um einen Kommentar hinzuzufügen.';

  @override
  String get deleteCommentConfirm =>
      'Möchtest du deinen Kommentar wirklich löschen?';

  @override
  String get save => 'Speichern';

  @override
  String get you => 'Du';

  @override
  String get followingTab => 'Gefolgt';

  @override
  String get users => 'Benutzer';

  @override
  String get user => 'Benutzer';

  @override
  String get follow => 'Folgen';

  @override
  String get following => 'Gefolgt';

  @override
  String get unfollow => 'Entfolgen';

  @override
  String get latestRatedTitles => 'Zuletzt bewertete Titel';

  @override
  String get emptyFollowingList => 'Du folgst noch keinen Benutzern.';

  @override
  String get emptyFollowingSearchHint =>
      'Suche nach Benutzern, um ihnen zu folgen und ihre Aktivitäten zu sehen.';

  @override
  String get searchUsers => 'Benutzer suchen';

  @override
  String get searchUsersPlaceholder => 'Benutzer suchen...';

  @override
  String get noUsersFound => 'Keine Benutzer gefunden';

  @override
  String get networkErrorMessage =>
      'Verbindung zum Server nicht möglich. Bitte überprüfe deine Internetverbindung.';

  @override
  String get publicProfileTitle => 'Öffentliches Profil';

  @override
  String get publicProfileSubtitle =>
      'Aktiviere dein öffentliches Profil, um deine gesehene Titel mit der Community zu teilen';

  @override
  String get privateProfileMessage => 'Dieses Profil ist privat';

  @override
  String get enablePublicProfileBanner =>
      'Aktiviere dein öffentliches Profil, um deine gesehene Titel mit der Community zu teilen. Es kann in den Einstellungen deaktiviert werden.';

  @override
  String get enablePublicProfileButton => 'Öffentliches Profil aktivieren';

  @override
  String get noWatchingNowTitles => 'Schaut gerade keine Titel';

  @override
  String get noRatedTitles => 'Keine bewerteten Titel';

  @override
  String get communityTabTitle => 'Community-Tab';

  @override
  String get communityTabSubtitle =>
      'Community-Tab in der Navigationsleiste anzeigen';

  @override
  String get emptyFollowingCommunityHint =>
      'Du kannst diesen Tab in den Einstellungen ausblenden, wenn du ihn nicht verwendest.';

  @override
  String get shareAppCommunityPrompt =>
      'Teile MovieScout mit deinen Bekannten und baue deine Community auf.';

  @override
  String get shareAppButton => 'MovieScout teilen';

  @override
  String get shareAppMessage =>
      'Tritt MovieScout bei, um Filme und Serien zu entdecken und zu teilen!';

  @override
  String get shareAppGooglePlay => 'Auf Google Play installieren:';

  @override
  String get settingsSectionPreferences => 'Inhaltseinstellungen';

  @override
  String get settingsSectionNotifications => 'Benachrichtigungen';

  @override
  String get settingsSectionCommunity => 'Community & Profil';

  @override
  String get settingsSectionTools => 'Werkzeuge & Funktionen';

  @override
  String get settingsSectionData => 'Daten & Import';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Verfügbarkeitsbenachrichtigungen aktiv';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Verfügbarkeitsbenachrichtigungen deaktiviert';

  @override
  String get settingsNotifySeasonComplete =>
      'Benachrichtigt bei kompletter Staffel';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Benachrichtigt nur bei der ersten Folge';

  @override
  String settingsProvidersCount(Object count) {
    return '$count Streaming-Dienste ausgewählt';
  }

  @override
  String get settingsProvidersNone => 'Keine Streaming-Dienste ausgewählt';

  @override
  String get settingsAiConfigured => 'API-Schlüssel konfiguriert';

  @override
  String get settingsAiNotConfigured => 'Kein API-Schlüssel konfiguriert';

  @override
  String get settingsProfilePublic => 'Sichtbar für die Community';

  @override
  String get settingsProfilePrivate => 'Privates Profil';

  @override
  String get settingsCommunityVisible => 'In der Navigationsleiste sichtbar';

  @override
  String get settingsCommunityHidden => 'Ausgeblendet';

  @override
  String get settingsEditVisible => 'Auf Titelseiten sichtbar';

  @override
  String get settingsEditHidden => 'Ausgeblendet';

  @override
  String get settingsImdbSubtitle => 'CSV-Datei (Watchlist und Bewertungen)';

  @override
  String get settingsTmdbSubtitle => 'Watchlist und Bewertungen';

  @override
  String get settingsDeleteAccountSubtitle => 'Unwiderrufliche Aktion';

  @override
  String get understood => 'Verstanden';

  @override
  String get settingsInfoProvidersTitle => 'Streaming-Dienste';

  @override
  String get settingsInfoProvidersIntro =>
      'Wie nutzt MovieScout deine Streaming-Dienste?';

  @override
  String get settingsInfoProvidersItem1Title =>
      'Verfügbarkeitsbenachrichtigungen';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout aktualisiert regelmäßig jeden Titel deiner Watchlist über TMDb (mit Streaming-Daten von JustWatch). Sobald ein Titel auf einer deiner hier gewählten Plattformen verfügbar ist, wirst du benachrichtigt.';

  @override
  String get settingsInfoProvidersItem2Title => 'Such- und Listenfilter';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtere den Katalog, um nur Inhalte deiner aktiven Abonnements zu sehen.';

  @override
  String get settingsInfoProvidersItem3Title => 'Regionales Angebot';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'Die Verfügbarkeit passt sich automatisch an das in den Einstellungen gewählte Land an.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Wie funktionieren Benachrichtigungen?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Automatische Benachrichtigungen über Verfügbarkeit';

  @override
  String get settingsInfoNotificationsItem1Title =>
      'Watchlist-Veröffentlichungen';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Erhalte Benachrichtigungen, wenn ein Titel deiner Watchlist auf deinen Diensten verfügbar wird.';

  @override
  String get settingsInfoNotificationsItem2Title => 'Neue Serienstaffeln';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Standardmäßig wirst du bei der ersten Folge benachrichtigt. Bei \'Komplette Staffel\' erst, wenn alle Folgen ausgestrahlt wurden.';

  @override
  String get settingsInfoNotificationsItem3Title => 'Hintergrundprüfung';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout prüft Aktualisierungen leise und akkuschonend im Hintergrund.';

  @override
  String get settingsInfoAiTitle => 'Künstliche Intelligenz';

  @override
  String get settingsInfoAiIntro => 'Verbesserte Übersetzung und Titelsuche';

  @override
  String get settingsInfoAiItem1Title => 'Kontextbezogene Übersetzungen';

  @override
  String get settingsInfoAiItem1Desc =>
      'Erzeugt filmbezogene Übersetzungen für Beschreibungen und Titel, wenn diese in deiner Sprache fehlen.';

  @override
  String get settingsInfoAiItem2Title => 'Intelligente Suche';

  @override
  String get settingsInfoAiItem2Desc =>
      'Finde Filme anhand von Szenenbeschreibungen oder Handlungen, selbst wenn du den Titel vergessen hast.';

  @override
  String get settingsInfoAiItem3Title => 'Sicherer API-Schlüssel';

  @override
  String get settingsInfoAiItem3Desc =>
      'Dein API-Schlüssel wird sicher und privat nur auf deinem Gerät gespeichert.';

  @override
  String get settingsInfoAiNote =>
      'Wichtig: Kostenlose KI-Modelle können langsamere Reaktionszeiten oder vorübergehende Nutzungslimits haben.';

  @override
  String get settingsInfoProfileTitle => 'Öffentliches Profil & Community';

  @override
  String get settingsInfoProfileIntro =>
      'Die Community-Funktionen von MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Aktivität teilen';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Ermöglicht anderen Nutzern, dein Profil zu finden und deine Watchlist und Bewertungen zu sehen.';

  @override
  String get settingsInfoProfileItem2Title => 'Volle Kontrolle';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Du kannst jederzeit zum privaten Modus wechseln. Es werden nur öffentliche Titel und Bewertungen geteilt, niemals persönliche Daten.';

  @override
  String get settingsInfoProfileItem3Title => 'Community-Tab';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Zeige oder verberge den Community-Tab in der unteren Leiste nach deinen Wünschen.';

  @override
  String get settingsInfoEditTitle => 'Zusammenarbeit und Bearbeitung auf TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Hilf mit, die freie Datenbank zu erweitern und Informationen zu verbessern.';

  @override
  String get settingsInfoEditItem1Title => 'Direkter Zugriff aus den Details';

  @override
  String get settingsInfoEditItem1Desc =>
      'Zeigt ein Stiftsymbol in Film- und Seriendetails an, um direkt zu deren Bearbeitungsseite auf TMDb zu gelangen.';

  @override
  String get settingsInfoEditItem2Title => 'Community und offene Daten';

  @override
  String get settingsInfoEditItem2Desc =>
      'Alle Daten in MovieScout stammen von The Movie Database (TMDb), einem weltweiten Gemeinschaftsprojekt.';

  @override
  String get settingsInfoEditItem3Title =>
      'Inhalte und Übersetzungen verbessern';

  @override
  String get settingsInfoEditItem3Desc =>
      'Du kannst Titel, Inhaltsangaben und Details in jeder Sprache hinzufügen oder korrigieren.';

  @override
  String get settingsInfoEditNote =>
      'Um Inhalte auf TMDb zu bearbeiten, benötigst du lediglich ein kostenloses Konto auf themoviedb.org.';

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
  String get discoveryDurationShort => 'Kurze Filme (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Kurzfilme (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Nur auf deinen Plattformen verfügbar';

  @override
  String get noProvidersSelectedPrompt =>
      'Wähle deine Plattformen aus, um nur aktuell verfügbare Titel zu sehen.';

  @override
  String get emptyWatchlistTitle => 'Deine Merkliste ist leer';

  @override
  String get emptyWatchlistMessage =>
      'Speichere Filme und Serien, die du später ansehen möchtest.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Melde dich an, um deine Merkliste zu speichern und auf allen Geräten zu synchronisieren.';

  @override
  String get emptySearchTitle => 'Keine Ergebnisse';

  @override
  String get emptySearchMessage =>
      'Keine passenden Titel oder Personen gefunden. Überprüfe die Schreibweise oder versuche andere Suchbegriffe.';

  @override
  String get emptyDiscoveryTitle => 'Keine Titel gefunden';

  @override
  String get emptyDiscoveryMessage =>
      'Keine Titel entsprechen allen ausgewählten Filtern. Versuche, Filter anzupassen oder zurückzusetzen.';

  @override
  String get emptyRatesMessage =>
      'Bewerte gesehene Filme und Serien, um dich an deinen Eindruck zu erinnern und bessere Empfehlungen zu erhalten.';

  @override
  String get emptyFollowingGuestTitle => 'Verbinde dich mit der Community';

  @override
  String get emptyFollowingGuestMessage =>
      'Melde dich an, um anderen Nutzern zu folgen, Entdeckungen zu teilen und Bewertungen auszutauschen.';

  @override
  String get existingTranslation => 'Vorhandene Übersetzung';

  @override
  String otherTranslations(Object count) {
    return 'Weitere Übersetzungen ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Noch kein optimierter Prompt für $language vorhanden (Englisch wird verwendet).';
  }

  @override
  String get aiPromptRequestButton => 'Anfragen';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Anfrage für KI-Übersetzungs-Prompt: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Hallo,\n\nich möchte einen optimierten KI-Übersetzungs-Prompt für $language ($code) anfragen.\n\nBei Bedarf helfe ich auch gerne beim Verfassen oder Überprüfen des Prompts in dieser Sprache.';
  }

  @override
  String get applyTranslationToTmdb => 'Auf TMDb öffnen und ausfüllen';

  @override
  String get tmdbEditPageTitle => 'Auf TMDb bearbeiten';

  @override
  String get tmdbInjectTranslation => 'Felder ausfüllen';

  @override
  String get tmdbEditLoginRequired =>
      'Melde dich bei TMDb an; die Felder werden automatisch ausgefüllt, sobald die Bearbeitungsseite geladen ist.';

  @override
  String get tmdbTranslationInjected =>
      'Felder mit der Übersetzung ausgefüllt. Überprüfe und speichere deine Änderungen auf TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Bearbeitungsfelder wurden hier nicht erkannt. Öffne die Übersetzungsfelder und tippe auf Felder ausfüllen.';

  @override
  String get sessionExpiredMessage =>
      'Deine Sitzung wurde unerwartet beendet. Bitte melde dich erneut an.';

  @override
  String get tmdbSaveTranslation => 'Auf TMDb speichern';

  @override
  String get tmdbSaveButtonNotFound =>
      'Speichern-Schaltfläche wurde auf dieser Seite nicht gefunden.';

  @override
  String get emptyNotificationsTitle => 'Keine Benachrichtigungen';

  @override
  String get emptyNotificationsMessage =>
      'Hier erscheinen Hinweise, sobald Titel auf deiner Merkliste verfügbar sind oder eine neue Staffel startet.';

  @override
  String get emptyRegionsFound => 'Keine Regionen gefunden';

  @override
  String get emptyTranslationsTitle => 'Keine Übersetzungen';

  @override
  String get emptyTranslationsMessage =>
      'Für diesen Titel wurden keine Übersetzungen gefunden.';

  @override
  String get emptyCreditsTitle => 'Keine Mitwirkungen';

  @override
  String get emptyCreditsMessage =>
      'Für diese Person wurden in diesem Bereich keine Filme oder Serien gefunden.';

  @override
  String get emptyPeopleFound => 'Keine Personen gefunden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get publicCommentTitle => 'Öffentlicher Kommentar';

  @override
  String get privateCommentTitle => 'Privater Kommentar';

  @override
  String get publicCommentSubtitle => 'Für alle sichtbar';

  @override
  String get privateCommentSubtitle => 'Nur für dich sichtbar';

  @override
  String get publicCommentBadge => 'Öffentlich';

  @override
  String get privateCommentBadge => 'Privat';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardChangesMessage =>
      'Du hast ungespeicherte Änderungen. Wenn du jetzt gehst, gehen sie verloren.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get makeCommentPublic => 'Öffentlich machen';

  @override
  String get makeCommentPrivate => 'Privat machen';

  @override
  String get loginOrDivider => 'oder';

  @override
  String get emailAddressLabel => 'E-Mail-Adresse';

  @override
  String get emailAddressHint => 'name@beispiel.de';

  @override
  String get emailInvalidError => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get otpSendCodeButton => 'Code per E-Mail erhalten';

  @override
  String get otpCodeLabel => 'Bestätigungscode';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Wir haben einen 8-stelligen Code an $email gesendet.';
  }

  @override
  String get otpVerifyButton => 'Bestätigen und anmelden';

  @override
  String get otpResendButton => 'Code erneut senden';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Erneut senden in $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'E-Mail ändern';

  @override
  String get otpInvalidCodeError => 'Der Code ist ungültig oder abgelaufen.';

  @override
  String get otpSendFailedError =>
      'Der Code konnte nicht gesendet werden. Bitte versuche es später erneut.';

  @override
  String get otpRateLimitError =>
      'Zu viele Versuche. Bitte warte einen Moment, bevor du es erneut versuchst.';

  @override
  String get editUsernameTitle => 'Benutzername';

  @override
  String get editUsernameHint => 'So sehen dich andere Nutzer';

  @override
  String get usernameInvalidError =>
      'Gib einen gültigen Benutzernamen ein (max. 50 Zeichen).';

  @override
  String get usernameUpdatedSuccess => 'Benutzername aktualisiert';

  @override
  String get usernameNotSet => 'Nicht festgelegt';

  @override
  String otpEmailSubject(Object code) {
    return 'Dein MovieScout-Anmeldecode: $code';
  }

  @override
  String get otpEmailHeading => 'Bestätigungscode';

  @override
  String get otpEmailIntro =>
      'Gib diesen 8-stelligen Code in MovieScout ein, um dich anzumelden:';

  @override
  String get otpEmailExpiry =>
      'Dieser Code läuft bald ab. Falls du diese E-Mail nicht angefordert hast, kannst du sie ignorieren.';

  @override
  String get otpEmailFooter => 'Das MovieScout-Team';

  @override
  String get otpEmailMadeIn => 'Mit ❤️ aus Barcelona gemacht';

  @override
  String get avatarChangeButton => 'Foto ändern';

  @override
  String get avatarRemoveButton => 'Foto entfernen';

  @override
  String get avatarUpdatedSuccess => 'Profilfoto aktualisiert';

  @override
  String get avatarRemovedSuccess => 'Profilfoto entfernt';

  @override
  String get avatarUploadError =>
      'Das Profilfoto konnte nicht aktualisiert werden.';

  @override
  String get avatarTooLargeError =>
      'Das Bild ist zu groß (max. 200 KB nach Komprimierung).';

  @override
  String get avatarInvalidTypeError =>
      'Nicht unterstütztes Bildformat. Verwende JPG, PNG oder WebP.';
}
