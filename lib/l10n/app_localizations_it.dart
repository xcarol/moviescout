// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Scaricamento dettagli titolo';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Recupero dati per i titoli ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Aggiornamento piattaforme';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Verifica disponibilità ($progress/$total)...';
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
  String get selectLanguage => 'Seleziona la lingua';

  @override
  String get messageEmptyLogin => 'Accedi a MovieScout';

  @override
  String get searchAiHint => 'Descrivi il film o la serie che stai cercando...';

  @override
  String get searchBarHint => 'Film, serie TV, persone...';

  @override
  String get searchAiTooltip => 'Ricerca Intelligente (IA)';

  @override
  String get searchTitle => 'Cerca';

  @override
  String get searchPerson => 'Cerca una persona';

  @override
  String get gallery => 'Galleria';

  @override
  String get searchProvider => 'Cerca una piattaforma';

  @override
  String get trailer => 'Trailer';

  @override
  String get includeGenres => 'Includi';

  @override
  String get excludeGenres => 'Escludi';

  @override
  String get pressBackAgainToExit => 'Premi di nuovo per uscire';

  @override
  String get back => 'Indietro';

  @override
  String get username => 'Nome utente';

  @override
  String get anonymousUser => 'Utente anonimo';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get login => 'Accedi';

  @override
  String get logout => 'Esci';

  @override
  String get loginSuccess => 'Accesso effettuato con successo.';

  @override
  String get loginFailed => 'Nome utente o password errati.';

  @override
  String get logoutSuccess => 'Disconnessione completata.';

  @override
  String get loginToTmdb => 'Accedi a TMDb';

  @override
  String get completeLoginToTmdb => 'Completa il processo di accesso';

  @override
  String get signInToWatchlist =>
      'Devi aver effettuato l\'accesso per aggiungere titoli.';

  @override
  String get tvShow => 'Serie TV';

  @override
  String get movie => 'Film';

  @override
  String get select => 'Seleziona';

  @override
  String get imdbImport => 'Importa IMDb';

  @override
  String get imdbImportHint => 'Seleziona un file CSV esportato da IMDb';

  @override
  String get imdbImportWatchlist => 'Importa Watchlist';

  @override
  String get imdbImportRateslist => 'Importa valutazioni';

  @override
  String get missingDescription => 'Descrizione mancante';

  @override
  String get flatrateProviders => 'Abbonamento';

  @override
  String get rentProviders => 'Noleggio';

  @override
  String get buyProviders => 'Acquisto';

  @override
  String get freeProviders => 'Gratis';

  @override
  String get adsProviders => 'Con pubblicità';

  @override
  String get allTypes => 'Titoli';

  @override
  String get movies => 'Film';

  @override
  String get tvshows => 'Serie TV';

  @override
  String get miniseries => 'Miniserie';

  @override
  String get collection => 'Saga';

  @override
  String get seeCollection => 'Vedi saga';

  @override
  String get sortAlphabetically => 'Alfabetico';

  @override
  String get sortRating => 'Valutazione';

  @override
  String get sortUserRating => 'Mia valutazione';

  @override
  String get sortReleaseDate => 'Data di uscita';

  @override
  String get sortRuntime => 'Durata';

  @override
  String get sortDateRated => 'Data valutazione';

  @override
  String get sortRelevance => 'Rilevanza';

  @override
  String get sortAddedOrder => 'Data di aggiunta';

  @override
  String get genres => 'Generi';

  @override
  String get titles => 'Titoli';

  @override
  String get rate_date => 'Data di valutazione';

  @override
  String get your_rate => 'Il tuo voto';

  @override
  String get reset_rate => 'Azzera voto';

  @override
  String get emptyRates => 'Non hai ancora valutato alcun titolo.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Segna come visto';

  @override
  String get ratedOnly => 'Valutati';

  @override
  String get seenOnly => 'Visti';

  @override
  String get followingOnly => 'Seguiti';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Lista valutazioni';

  @override
  String get yes => 'Sì';

  @override
  String get cancel => 'Annulla';

  @override
  String get originaTitle => 'Titolo originale';

  @override
  String get originalLanguage => 'Lingua originale';

  @override
  String get originCountry => 'Paese';

  @override
  String get defaultScheme => 'Predefinito';

  @override
  String get about => 'Info...';

  @override
  String get aboutDescription =>
      'MovieScout è il tuo tracker di film e serie con dati di TMDb, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Visita il progetto su ';

  @override
  String get apiDisclaimer =>
      'Questo prodotto utilizza le API TMDb ma non è approvato o certificato da TMDb.';

  @override
  String get privacyDisclaimerPrefix => 'Leggi l\' ';

  @override
  String get privacyDisclaimer => 'informativa sulla privacy';

  @override
  String get recommended => 'Consigliati';

  @override
  String get providersTitle => 'Piattaforme di streaming';

  @override
  String get providers => 'Piattaforme';

  @override
  String get filterByProviders => 'Solo disponibili';

  @override
  String get noProvidersAvailable => 'Nessuna piattaforma disponibile';

  @override
  String get discoverlistTitle => 'Scopri';

  @override
  String get notReleasedYet => 'Non ancora uscito';

  @override
  String get unknownDuration => 'Durata non specificata.';

  @override
  String get cast => 'Cast';

  @override
  String get crew => 'Troupe';

  @override
  String get seeThemAll => 'Vedi tutti';

  @override
  String get ratedCredits => 'Titoli valutati';

  @override
  String get birthDate => 'Data di nascita';

  @override
  String get deathDate => 'Data di morte';

  @override
  String get placeOfBirth => 'Luogo di nascita';

  @override
  String get years => 'Anni';

  @override
  String get job => 'Ruolo';

  @override
  String get department => 'Dipartimento';

  @override
  String get watchingNow => 'In visione';

  @override
  String get pinLimitReached => 'Hai raggiunto il limite di 5 titoli fissati.';

  @override
  String get pin => 'Fissa';

  @override
  String get unpin => 'Sblocca';

  @override
  String get notificationTitle => 'Ora disponibile!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title è ora disponibile su $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'Nuova stagione!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nuova stagione di $title disponibile su $provider.';
  }

  @override
  String get selectRegion => 'Seleziona regione';

  @override
  String get searchRegion => 'Cerca regione';

  @override
  String get regionAuto => 'Rilevamento automatico (IP)';

  @override
  String get shareLink => 'Condividi';

  @override
  String get director => 'Regista';

  @override
  String get creator => 'Creatore';

  @override
  String get writer => 'Sceneggiatore';

  @override
  String seasonsCount(Object count) {
    return '$count stag.';
  }

  @override
  String get notifications => 'Notifiche';

  @override
  String get notificationsPermissionRequired =>
      'Devi consentire le notifiche nelle impostazioni di sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Per ricevere aggiornamenti sulla disponibilità dei film e nuove stagioni, attiva le notifiche.';

  @override
  String get openSettings => 'Apri impostazioni';

  @override
  String get settings => 'Impostazioni';

  @override
  String get errorMessageGeneric =>
      'Si è verificato un errore. Riprova più tardi.';

  @override
  String get notificationsHistory => 'Ultime notifiche';

  @override
  String get notifyCompleteSeason => 'Notifica stagione completa';

  @override
  String get episodes => 'Episodi';

  @override
  String get selectSeason => 'Vedi le stagioni';

  @override
  String seasonLabel(Object count) {
    return 'Stagione $count';
  }

  @override
  String get notifyTitle => 'Notifica nuove stagioni';

  @override
  String get notifyMessage =>
      'Vuoi ricevere una notifica quando va in onda una nuova stagione?';

  @override
  String get no => 'No';

  @override
  String get none => 'Nessuno';

  @override
  String get results => 'Risultati';

  @override
  String inRoleContext(Object context) {
    return ' in $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episodio $count';
  }

  @override
  String get edit => 'Modifica';

  @override
  String get showEditContent => 'Mostra pulsante di modifica';

  @override
  String get translations => 'Traduzioni';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get close => 'Chiudi';

  @override
  String get autoTranslation => 'Traduzione automatica';

  @override
  String get originalText => 'Testo originale';

  @override
  String get addToHomeScreen => 'Aggiungi alla schermata Home';

  @override
  String get shortcutFailed => 'Impossibile aggiungere scorciatoia';

  @override
  String get rate => 'Valuta';

  @override
  String get watchOn => 'Ulteriori informazioni';

  @override
  String get status => 'Stato';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Intelligenza Artificiale';

  @override
  String get aiSettingsSubtitle => 'Ricerca intelligente e funzionalità IA';

  @override
  String get aiProviderLabel => 'Fornitore di IA';

  @override
  String get aiGoogleSettingsDescription =>
      'L\'IA ti permette di trovare film e serie con descrizioni naturali. Per usarle gratuitamente, ottieni una chiave API su Google AI Studio (senza carta di credito).';

  @override
  String get aiGoogleGetApiKeyButton => 'Ottieni chiave su Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Chiave API Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'es. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Sei sicuro di voler eliminare la chiave API di Google AI Studio da questo dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'L\'IA ti permette di trovare film e serie con descrizioni naturali. Ottieni una chiave API gratuita su OpenRouter.';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Ottieni chiave su OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Chiave API OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Salva chiave';

  @override
  String get aiDeleteKeyButton => 'Elimina';

  @override
  String get aiKeySaved => 'Chiave API salvata con successo';

  @override
  String get aiKeyCleared => 'Chiave API eliminata';

  @override
  String get aiStatusNotConfigured => 'Chiave API non configurata';

  @override
  String get aiModelLabel => 'Modello di IA';

  @override
  String get aiModelHelper =>
      'Seleziona il modello da utilizzare per ricerche e traduzioni. I modelli gratuiti non consumano crediti.';

  @override
  String get aiThinkingLabel => 'Livello di ragionamento';

  @override
  String get aiThinkingHelper =>
      'Controlla la profondità di ragionamento del modello. Livelli più alti migliorano la qualità ma possono richiedere più tempo.';

  @override
  String get aiThinkingLow => 'Basso';

  @override
  String get aiThinkingMedium => 'Medio';

  @override
  String get aiThinkingHigh => 'Alto';

  @override
  String get aiOpenRouterModelFreeLabel => 'Gratuito (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automatico (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Modello personalizzato...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'es. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Elimina';

  @override
  String get aiDeleteConfirmTitle => 'Elimina chiave API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Sei sicuro di voler eliminare la chiave API? OpenRouter non consente di visualizzarla dopo la creazione.';

  @override
  String get searchTimeout => 'La ricerca ha impiegato troppo tempo. Riprova.';

  @override
  String get aiSearchTimeout =>
      'La ricerca IA è scaduta. Prova con una descrizione più breve.';

  @override
  String get aiSearchError =>
      'Si è verificato un errore durante la ricerca IA.';

  @override
  String get aiTranslationTimeout =>
      'La traduzione con IA ha impiegato troppo tempo a rispondere. Riprova più tardi o cambia modello.';

  @override
  String get aiTranslationError =>
      'Si è verificato un errore durante la traduzione con IA. Riprova.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Limite API superato. Attendi $seconds secondi prima di riprovare.';
  }

  @override
  String get aiRateLimitGeneric => 'Limite API superato. Attendi un momento.';

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get loginSubtitle =>
      'Accedi per salvare e sincronizzare le tue liste e le tue valutazioni.';

  @override
  String get googleSignInButton => 'Continua con Google';

  @override
  String get tmdbAccount => 'Account TMDb';

  @override
  String get tmdbImport => 'Importa TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importa TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importa i tuoi dati TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Puoi importare la watchlist e i voti dal tuo account TMDb. Accedi a TMDb per iniziare.';

  @override
  String get tmdbImportStartButton => 'Avvia importazione';

  @override
  String get tmdbImportSuccess => 'Dati importati con successo!';

  @override
  String get tmdbImportDownloadingWatchlist => 'Scaricamento watchlist...';

  @override
  String get tmdbImportDownloadingRateslist => 'Scaricamento voti...';

  @override
  String get tmdbImportDownloadingEpisodes => 'Scaricamento episodi votati...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count titoli nella watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count titoli valutati';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episodi valutati';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronizza con l\'account';

  @override
  String get tmdbImportUploading => 'Caricamento sul tuo account...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count elementi sincronizzati con il tuo account';
  }

  @override
  String get tmdbImportError => 'Errore durante l\'importazione dei dati';

  @override
  String get tmdbImportConsentText =>
      'L\'importazione aggiungerà in sicurezza le tue liste e voti TMDb al tuo account MovieScout.';

  @override
  String get loginConsentText =>
      'Accedendo, accetti di memorizzare i dati sui server di MovieScout secondo i nostri ';

  @override
  String get termsOfService => 'termini di servizio';

  @override
  String get andThe => ' e l\'';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountConfirmTitle => 'Elimina account';

  @override
  String get deleteAccountConfirmMessage =>
      'Sei sicuro di voler eliminare il tuo account? Questa azione è irreversibile.';

  @override
  String get deleteAccountSuccess =>
      'Il tuo account è stato eliminato con successo';

  @override
  String get deleteAccountError =>
      'Errore durante l\'eliminazione dell\'account';

  @override
  String get comments => 'Commenti';

  @override
  String get addComment => 'Aggiungi commento';

  @override
  String get editComment => 'Modifica commento';

  @override
  String get deleteComment => 'Elimina commento';

  @override
  String get writeComment => 'Scrivi un commento...';

  @override
  String get noCommentsYet => 'Ancora nessun commento';

  @override
  String get signInToComment =>
      'Devi aver effettuato l\'accesso per aggiungere un commento.';

  @override
  String get deleteCommentConfirm =>
      'Sei sicuro di voler eliminare il tuo commento?';

  @override
  String get save => 'Salva';

  @override
  String get you => 'Tu';

  @override
  String get followingTab => 'Seguiti';

  @override
  String get users => 'Utenti';

  @override
  String get user => 'Utente';

  @override
  String get follow => 'Segui';

  @override
  String get following => 'Seguito';

  @override
  String get unfollow => 'Non seguire più';

  @override
  String get latestRatedTitles => 'Ultimi titoli valutati';

  @override
  String get emptyFollowingList => 'Non stai ancora seguendo nessun utente.';

  @override
  String get emptyFollowingSearchHint =>
      'Cerca utenti per seguirli e vedere la loro attività.';

  @override
  String get searchUsers => 'Cerca utenti';

  @override
  String get searchUsersPlaceholder => 'Cerca un utente...';

  @override
  String get noUsersFound => 'Nessun utente trovato';

  @override
  String get networkErrorMessage =>
      'Impossibile connettersi al server. Verifica la tua connessione Internet.';

  @override
  String get publicProfileTitle => 'Profilo pubblico';

  @override
  String get publicProfileSubtitle =>
      'Attiva il tuo profilo pubblico per condividere ciò che guardi con la community';

  @override
  String get privateProfileMessage => 'Questo profilo è privato';

  @override
  String get enablePublicProfileBanner =>
      'Attiva il tuo profilo pubblico per condividere ciò che guardi con la community. Può essere disattivato dalle impostazioni.';

  @override
  String get enablePublicProfileButton => 'Attiva profilo pubblico';

  @override
  String get noWatchingNowTitles => 'Non sta guardando alcun titolo al momento';

  @override
  String get noRatedTitles => 'Nessun titolo valutato';

  @override
  String get communityTabTitle => 'Scheda community';

  @override
  String get communityTabSubtitle =>
      'Mostra la scheda community nella barra di navigazione';

  @override
  String get emptyFollowingCommunityHint =>
      'Puoi nascondere questa scheda dalle impostazioni se non la usi.';

  @override
  String get shareAppCommunityPrompt =>
      'Condividi MovieScout con i tuoi conoscenti e inizia a creare la tua comunità.';

  @override
  String get shareAppButton => 'Condividi MovieScout';

  @override
  String get shareAppMessage =>
      'Unisciti a MovieScout per scoprire e condividere film e serie TV!';

  @override
  String get shareAppGooglePlay => 'Installala su Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferenze di contenuto';

  @override
  String get settingsSectionNotifications => 'Notifiche';

  @override
  String get settingsSectionCommunity => 'Community e profilo';

  @override
  String get settingsSectionTools => 'Strumenti e funzionalità';

  @override
  String get settingsSectionData => 'Dati e importazione';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Avvisi di disponibilità attivi';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Avvisi di disponibilità disattivati';

  @override
  String get settingsNotifySeasonComplete =>
      'Notifica quando la stagione è completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Notifica solo all\'uscita del primo episodio';

  @override
  String settingsProvidersCount(Object count) {
    return '$count piattaforme selezionate';
  }

  @override
  String get settingsProvidersNone => 'Nessuna piattaforma selezionata';

  @override
  String get settingsAiConfigured => 'Chiave API configurata';

  @override
  String get settingsAiNotConfigured => 'Nessuna chiave configurata';

  @override
  String get settingsProfilePublic => 'Visibile alla community';

  @override
  String get settingsProfilePrivate => 'Profilo privato';

  @override
  String get settingsCommunityVisible => 'Visibile nella barra di navigazione';

  @override
  String get settingsCommunityHidden => 'Nascosta';

  @override
  String get settingsEditVisible => 'Visibili sulle schede';

  @override
  String get settingsEditHidden => 'Nascosti';

  @override
  String get settingsImdbSubtitle => 'File CSV (watchlist e valutazioni)';

  @override
  String get settingsTmdbSubtitle => 'Watchlist e valutazioni';

  @override
  String get settingsDeleteAccountSubtitle => 'Azione irreversibile';

  @override
  String get understood => 'Ho capito';

  @override
  String get settingsInfoProvidersTitle => 'Piattaforme di streaming';

  @override
  String get settingsInfoProvidersIntro =>
      'Come utilizza MovieScout le tue piattaforme?';

  @override
  String get settingsInfoProvidersItem1Title => 'Avvisi di disponibilità';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout aggiorna periodicamente ogni titolo della tua watchlist da TMDb (con i dati di streaming forniti da JustWatch). Se è trasmesso su una delle piattaforme selezionate qui, riceverai una notifica.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro nelle ricerche';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtra rapidamente il catalogo per vedere solo i contenuti disponibili con i tuoi abbonamenti attivi.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catalogo regionale';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'La disponibilità si adatta automaticamente al paese selezionato nelle impostazioni.';

  @override
  String get settingsInfoNotificationsTitle => 'Come funzionano le notifiche?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Avvisi automatici di disponibilità';

  @override
  String get settingsInfoNotificationsItem1Title => 'Uscite della watchlist';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Ricevi un avviso quando un titolo della tua watchlist diventa disponibile sulle tue piattaforme selezionate.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Nuove stagioni di serie TV';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Per impostazione predefinita ti avvisiamo al primo episodio. Con \'Stagione completa\' attiva, l\'avviso attende che tutti gli episodi siano trasmessi.';

  @override
  String get settingsInfoNotificationsItem3Title => 'Controlli in background';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout controlla gli aggiornamenti periodicamente in modo silenzioso e senza consumare batteria.';

  @override
  String get settingsInfoAiTitle => 'Intelligenza Artificiale';

  @override
  String get settingsInfoAiIntro =>
      'Miglioramenti nella ricerca e traduzione dei titoli';

  @override
  String get settingsInfoAiItem1Title => 'Traduzioni contestuali';

  @override
  String get settingsInfoAiItem1Desc =>
      'Genera traduzioni naturali di trame e titoli adatte al contesto cinematografico quando non sono disponibili nella tua lingua.';

  @override
  String get settingsInfoAiItem2Title => 'Ricerca intelligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Trova film descrivendo scene, trame o personaggi anche se non ricordi il titolo esatto.';

  @override
  String get settingsInfoAiItem3Title => 'Chiave privata e sicura';

  @override
  String get settingsInfoAiItem3Desc =>
      'La tua chiave API è salvata in modo sicuro e privato solo sul tuo dispositivo.';

  @override
  String get settingsInfoAiNote =>
      'Importante: I modelli gratuiti di IA possono presentare tempi di risposta più lenti o limiti temporanei di richieste.';

  @override
  String get settingsInfoProfileTitle => 'Profilo Pubblico & Community';

  @override
  String get settingsInfoProfileIntro => 'La dimensione sociale di MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Condividi la tua attività';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permette ad altri utenti di trovare il tuo profilo, seguirti e scoprire cosa stai guardando e votando.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacy garantita';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Puoi passare alla modalità privata in qualsiasi momento. Vengono condivisi solo titoli e valutazioni, mai dati personali.';

  @override
  String get settingsInfoProfileItem3Title => 'Scheda community';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Mostra o nascondi la scheda community nella barra inferiore in base alle tue preferenze.';

  @override
  String get settingsInfoEditTitle => 'Collaborazione e modifica su TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Aiuta a far crescere il database aperto e a migliorare le informazioni.';

  @override
  String get settingsInfoEditItem1Title => 'Accesso diretto dalla scheda';

  @override
  String get settingsInfoEditItem1Desc =>
      'Mostra un\'icona a matita nelle schede di film e serie per accedere direttamente alla pagina di modifica.';

  @override
  String get settingsInfoEditItem2Title => 'Comunità e dati aperti';

  @override
  String get settingsInfoEditItem2Desc =>
      'Tutte le informazioni di MovieScout provengono da The Movie Database (TMDb), un progetto collaborativo della comunità.';

  @override
  String get settingsInfoEditItem3Title =>
      'Miglioramento di contenuti e traduzioni';

  @override
  String get settingsInfoEditItem3Desc =>
      'Puoi aggiungere o correggere titoli, trame e dettagli in qualsiasi lingua a beneficio di tutti.';

  @override
  String get settingsInfoEditNote =>
      'Per modificare contenuti su TMDb basta accedere con un account gratuito su themoviedb.org.';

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
  String get discoveryDurationShort => 'Film corti (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Cortometraggi (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Disponibili solo sulle tue piattaforme';

  @override
  String get noProvidersSelectedPrompt =>
      'Seleziona le tue piattaforme per vedere solo i titoli disponibili adesso.';

  @override
  String get emptyWatchlistTitle => 'La tua lista è vuota';

  @override
  String get emptyWatchlistMessage =>
      'Salva i film e le serie TV che desideri guardare più tardi.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Accedi per salvare la tua lista e sincronizzarla su tutti i tuoi dispositivi.';

  @override
  String get emptySearchTitle => 'Nessun risultato';

  @override
  String get emptySearchMessage =>
      'Nessun titolo o persona corrisponde alla ricerca. Controlla l\'ortografia o prova con altri termini.';

  @override
  String get emptyDiscoveryTitle => 'Nessun titolo trovato';

  @override
  String get emptyDiscoveryMessage =>
      'Nessun titolo corrisponde a tutti i filtri selezionati. Prova a modificare o rimuovere alcuni filtri.';

  @override
  String get emptyRatesMessage =>
      'Valuta i film e le serie TV che hai visto per ricordare cosa ne pensi e ricevere consigli migliori.';

  @override
  String get emptyFollowingGuestTitle => 'Connettiti con la community';

  @override
  String get emptyFollowingGuestMessage =>
      'Accedi per seguire altri utenti, scoprire cosa guardano e condividere valutazioni.';

  @override
  String get existingTranslation => 'Traduzione esistente';

  @override
  String otherTranslations(Object count) {
    return 'Altre traduzioni ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Nessun prompt ottimizzato per $language ancora disponibile (verrà usato l\'inglese).';
  }

  @override
  String get aiPromptRequestButton => 'Richiedi';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Richiesta prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Ciao,\n\nVorrei richiedere un prompt di traduzione IA ottimizzato per $language ($code).\n\nSe utile, sarei anche disponibile a collaborare alla stesura o revisione del prompt in questa lingua.';
  }

  @override
  String get applyTranslationToTmdb => 'Apri su TMDb e compila';

  @override
  String get tmdbEditPageTitle => 'Modifica su TMDb';

  @override
  String get tmdbInjectTranslation => 'Compila campi';

  @override
  String get tmdbEditLoginRequired =>
      'Accedi a TMDb; i campi verranno compilati automaticamente al caricamento della pagina di modifica.';

  @override
  String get tmdbTranslationInjected =>
      'Campi compilati con la traduzione. Controlla e salva le modifiche su TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Campi di modifica non rilevati qui. Apri i campi di traduzione e tocca Compila campi.';

  @override
  String get sessionExpiredMessage =>
      'La tua sessione è stata chiusa in modo imprevisto. Effettua nuovamente l\'accesso.';

  @override
  String get tmdbSaveTranslation => 'Salva su TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Pulsante di salvataggio non trovato in questa pagina.';

  @override
  String get emptyNotificationsTitle => 'Nessuna notifica';

  @override
  String get emptyNotificationsMessage =>
      'Qui vedrai gli avvisi quando un titolo della tua lista sarà disponibile o uscirà una nuova stagione.';

  @override
  String get emptyRegionsFound => 'Nessuna regione trovata';

  @override
  String get emptyTranslationsTitle => 'Nessuna traduzione';

  @override
  String get emptyTranslationsMessage =>
      'Nessuna traduzione registrata trovata per questo titolo.';

  @override
  String get emptyCreditsTitle => 'Nessun credito';

  @override
  String get emptyCreditsMessage =>
      'Nessun film o serie TV trovata per questa persona in questa sezione.';

  @override
  String get emptyPeopleFound => 'Nessuna persona trovata';

  @override
  String get retry => 'Riprova';

  @override
  String get publicCommentTitle => 'Commento pubblico';

  @override
  String get privateCommentTitle => 'Commento privato';

  @override
  String get publicCommentSubtitle => 'Visibile a tutti';

  @override
  String get privateCommentSubtitle => 'Visibile solo a te';

  @override
  String get publicCommentBadge => 'Pubblico';

  @override
  String get privateCommentBadge => 'Privato';

  @override
  String get discardChangesTitle => 'Scartare le modifiche?';

  @override
  String get discardChangesMessage =>
      'Hai modifiche non salvate. Se esci ora, andranno perse.';

  @override
  String get discard => 'Scarta';

  @override
  String get makeCommentPublic => 'Rendi pubblico';

  @override
  String get makeCommentPrivate => 'Rendi privato';

  @override
  String get loginOrDivider => 'oppure';

  @override
  String get emailAddressLabel => 'Indirizzo email';

  @override
  String get emailAddressHint => 'nome@esempio.com';

  @override
  String get emailInvalidError => 'Inserisci un indirizzo email valido.';

  @override
  String get otpSendCodeButton => 'Ricevi un codice via email';

  @override
  String get otpCodeLabel => 'Codice di verifica';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Abbiamo inviato un codice di 8 cifre a $email.';
  }

  @override
  String get otpVerifyButton => 'Verifica e accedi';

  @override
  String get otpResendButton => 'Reinvia codice';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reinvia tra $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Cambia email';

  @override
  String get otpInvalidCodeError => 'Il codice non è valido o è scaduto.';

  @override
  String get otpSendFailedError =>
      'Impossibile inviare il codice. Riprova più tardi.';

  @override
  String get otpRateLimitError =>
      'Troppi tentativi. Attendi prima di riprovare.';

  @override
  String get editUsernameTitle => 'Nome utente';

  @override
  String get editUsernameHint => 'Come ti vedranno gli altri utenti';

  @override
  String get usernameInvalidError =>
      'Inserisci un nome utente valido (max 50 caratteri).';

  @override
  String get usernameUpdatedSuccess => 'Nome utente aggiornato';

  @override
  String get usernameNotSet => 'Non impostato';

  @override
  String otpEmailSubject(Object code) {
    return 'Il tuo codice di accesso MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Codice di verifica';

  @override
  String get otpEmailIntro =>
      'Inserisci questo codice di 8 cifre in MovieScout per accedere:';

  @override
  String get otpEmailExpiry =>
      'Questo codice scadrà presto. Se non hai richiesto questa email, puoi ignorarla.';

  @override
  String get otpEmailFooter => 'Il team di MovieScout';

  @override
  String get otpEmailMadeIn => 'Fatto con ❤️ da Barcellona';

  @override
  String get avatarChangeButton => 'Cambia foto';

  @override
  String get avatarRemoveButton => 'Rimuovi foto';

  @override
  String get avatarUpdatedSuccess => 'Foto del profilo aggiornata';

  @override
  String get avatarRemovedSuccess => 'Foto del profilo rimossa';

  @override
  String get avatarUploadError => 'Impossibile aggiornare la foto del profilo.';

  @override
  String get avatarTooLargeError =>
      'L\'immagine è troppo grande (max 200 KB dopo la compressione).';

  @override
  String get avatarInvalidTypeError =>
      'Formato immagine non supportato. Usa JPG, PNG o WebP.';
}
