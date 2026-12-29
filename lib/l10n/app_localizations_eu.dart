// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Basque (`eu`).
class AppLocalizationsEu extends AppLocalizations {
  AppLocalizationsEu([String locale = 'eu']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Xehetasunak deskargatzen';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Tituluaren datuak lortzen ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Plataformak eguneratzea';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Erabilgarritasuna egiaztatzen ($progress/$total)...';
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
  String get selectLanguage => 'Hautatu hizkuntza';

  @override
  String get messageEmptyLogin => 'Hasi saioa MovieScout-en';

  @override
  String get searchAiHint =>
      'Deskribatu bilatzen ari zaren filma edo seriea...';

  @override
  String get searchBarHint => 'Filmak, serieak, pertsonak...';

  @override
  String get searchAiTooltip => 'Bilaketa adimenduna (AI)';

  @override
  String get searchTitle => 'Bilatu';

  @override
  String get searchPerson => 'norbaiten bila';

  @override
  String get gallery => 'Galeria';

  @override
  String get searchProvider => 'Bilatu plataforma bat';

  @override
  String get trailer => 'Trailerra';

  @override
  String get includeGenres => 'Sartu';

  @override
  String get excludeGenres => 'Baztertu';

  @override
  String get pressBackAgainToExit => 'Sakatu berriro irteteko';

  @override
  String get back => 'Itzuli';

  @override
  String get username => 'Erabiltzailea';

  @override
  String get anonymousUser => 'Erabiltzailerik ez';

  @override
  String get loginTitle => 'Saioa hasi';

  @override
  String get login => 'Hasi saioa';

  @override
  String get logout => 'Amaitu saioa';

  @override
  String get loginSuccess => 'Saioa ongi hasi da.';

  @override
  String get loginFailed => 'Erabiltzaile-izena edo pasahitza okerra.';

  @override
  String get logoutSuccess => 'Saioa ondo itxi da.';

  @override
  String get loginToTmdb => 'Hasi saioa TMDb-en';

  @override
  String get completeLoginToTmdb => 'Osatu saioa hasteko';

  @override
  String get signInToWatchlist => 'Saioa hasi behar duzu izenburuak gehitzeko.';

  @override
  String get tvShow => 'Seriea';

  @override
  String get movie => 'Filma';

  @override
  String get select => 'Hautatu';

  @override
  String get imdbImport => 'IMDB inportazioa';

  @override
  String get imdbImportHint =>
      'Hautatu IMDBtik esportatutako CSV fitxategi bat';

  @override
  String get imdbImportWatchlist => 'Inportatu Ikustera';

  @override
  String get imdbImportRateslist => 'Inportatu Iritziak';

  @override
  String get missingDescription => 'Deskribapena falta da';

  @override
  String get flatrateProviders => 'Harpidetza';

  @override
  String get rentProviders => 'Alokairua';

  @override
  String get buyProviders => 'Erosketak';

  @override
  String get freeProviders => 'Doan';

  @override
  String get adsProviders => 'Iragarkiekin';

  @override
  String get allTypes => 'Baloreak';

  @override
  String get movies => 'Filmak';

  @override
  String get tvshows => 'Seriea';

  @override
  String get miniseries => 'Miniseriea';

  @override
  String get collection => 'Bilduma';

  @override
  String get seeCollection => 'Ikusi bilduma';

  @override
  String get sortAlphabetically => 'Alfabetikoa';

  @override
  String get sortRating => 'Ebaluazioa';

  @override
  String get sortUserRating => 'Balorazioa (Mia)';

  @override
  String get sortReleaseDate => 'Kaleratze data';

  @override
  String get sortRuntime => 'Iraupena';

  @override
  String get sortDateRated => 'Balorazio data';

  @override
  String get sortRelevance => 'Garrantzia';

  @override
  String get sortAddedOrder => 'Gehitutako data';

  @override
  String get genres => 'Generoak';

  @override
  String get titles => 'Baloreak';

  @override
  String get rate_date => 'Balorazio data';

  @override
  String get your_rate => 'Zure balorazioa';

  @override
  String get reset_rate => 'Ezabatu zure iritzia';

  @override
  String get emptyRates => 'Oraindik ez duzu titulurik baloratu.';

  @override
  String get seen => 'Ikusita';

  @override
  String get markAsSeen => 'Markatu ikusi bezala';

  @override
  String get ratedOnly => 'Baloratua';

  @override
  String get seenOnly => 'Ikuspegiak';

  @override
  String get followingOnly => 'Jarraian';

  @override
  String get watchlistTitle => 'ikusteko';

  @override
  String get rateslistTitle => 'Baloratua';

  @override
  String get yes => 'Bai';

  @override
  String get cancel => 'Utzi';

  @override
  String get originaTitle => 'Jatorrizko izenburua';

  @override
  String get originalLanguage => 'Jatorrizko hizkuntza';

  @override
  String get originCountry => 'Herrialdea';

  @override
  String get defaultScheme => 'Lehenetsia';

  @override
  String get about => 'Buruz...';

  @override
  String get aboutDescription =>
      'MovieScout zure film eta serie bilatzailea da, TMDb, OMDb eta JustWatch-en datuekin.';

  @override
  String get aboutGithub => 'Bisitatu proiektua helbidean';

  @override
  String get apiDisclaimer =>
      'Produktu honek TMDB APIa erabiltzen du, baina ez du TMDB-k onartzen edo ziurtatuta.';

  @override
  String get privacyDisclaimerPrefix => 'Kontsultatu';

  @override
  String get privacyDisclaimer => 'Pribatutasun-politika';

  @override
  String get recommended => 'Gomendagarria';

  @override
  String get providersTitle => 'Eduki-plataformak';

  @override
  String get providers => 'Plataformak';

  @override
  String get filterByProviders => 'Bakarrik eskuragarri';

  @override
  String get noProvidersAvailable => 'Ez dago plataformarik erabilgarri';

  @override
  String get discoverlistTitle => 'Ezagutu';

  @override
  String get notReleasedYet => 'Oraindik ez da kaleratu';

  @override
  String get unknownDuration => 'Iraupena zehaztu gabe.';

  @override
  String get cast => 'Antzezleak';

  @override
  String get crew => 'Talde teknikoa';

  @override
  String get seeThemAll => 'Ikusi guztiak';

  @override
  String get ratedCredits => 'Baloratutako kredituak';

  @override
  String get birthDate => 'Jaioteguna';

  @override
  String get deathDate => 'Heriotza-data';

  @override
  String get placeOfBirth => 'jaioterria';

  @override
  String get years => 'Urteak';

  @override
  String get job => 'Argitalpena';

  @override
  String get department => 'Saila';

  @override
  String get watchingNow => 'orain begira';

  @override
  String get pinLimitReached => 'Ezarritako 5 tituluren mugara iritsi zara.';

  @override
  String get pin => 'Ezarri';

  @override
  String get unpin => 'Ainguratu';

  @override
  String get notificationTitle => 'Orain eskuragarri!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title eskuragarri dago orain $provider-n.';
  }

  @override
  String get notificationNewSeasonTitle => 'Denboraldi berria!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return '$title denboraldi berria eskuragarri $provider-n.';
  }

  @override
  String get selectRegion => 'Aukeratu eskualdea';

  @override
  String get searchRegion => 'Eskualde bat bilatu';

  @override
  String get regionAuto => 'Detekzio automatikoa (IP)';

  @override
  String get shareLink => 'Partekatu';

  @override
  String get director => 'Zuzendaria';

  @override
  String get creator => 'Sortzailea';

  @override
  String get writer => 'Idazlea';

  @override
  String seasonsCount(Object count) {
    return '${count}tenp';
  }

  @override
  String get notifications => 'Jakinarazpenak';

  @override
  String get notificationsPermissionRequired =>
      'Sistemaren ezarpenetan jakinarazpenak onartu behar dituzu.';

  @override
  String get notificationsPermissionDescription =>
      'Filmen eta denboraldi berrien erabilgarritasunari buruzko jakinarazpenak jasotzeko, sistemaren ezarpenetan jakinarazpenak aktibatu behar dituzu.';

  @override
  String get openSettings => 'Ireki ezarpenak';

  @override
  String get settings => 'Konfigurazioa';

  @override
  String get errorMessageGeneric =>
      'Errore bat gertatu da. Saiatu berriro geroago.';

  @override
  String get notificationsHistory => 'Azken jakinarazpenak';

  @override
  String get notifyCompleteSeason => 'Jakinarazi denboraldi osoa';

  @override
  String get episodes => 'Pasarteak';

  @override
  String get selectSeason => 'Ikusi urtaroak';

  @override
  String seasonLabel(Object count) {
    return '$count denboraldia';
  }

  @override
  String get notifyTitle => 'Jakinarazi urtaro berriei';

  @override
  String get notifyMessage =>
      'Jakinarazpen bat jaso nahi duzu denboraldi berri bat emititzen denean?';

  @override
  String get no => 'Ez';

  @override
  String get none => 'Bat ere ez';

  @override
  String get results => 'Emaitzak';

  @override
  String inRoleContext(Object context) {
    return 'urtean $context';
  }

  @override
  String episodeLabel(Object count) {
    return '$count atala';
  }

  @override
  String get edit => 'Editatu';

  @override
  String get showEditContent => 'Erakutsi editatzeko botoia';

  @override
  String get translations => 'Itzulpenak';

  @override
  String get copiedToClipboard => 'Testua arbelean kopiatu da';

  @override
  String get close => 'Itxi';

  @override
  String get autoTranslation => 'Itzulpen automatikoa';

  @override
  String get originalText => 'Jatorrizko testua';

  @override
  String get addToHomeScreen => 'Gehitu hasierako pantailara';

  @override
  String get shortcutFailed => 'Ezin izan da lasterbidea gehitu';

  @override
  String get rate => 'Tarifa';

  @override
  String get watchOn => 'Informazio gehiago';

  @override
  String get status => 'Estatua';

  @override
  String get enableAiTranslation => 'AI';

  @override
  String get aiSettingsTitle => 'Adimen artifiziala';

  @override
  String get aiSettingsSubtitle => 'Bilaketa adimenduna eta AI Ezaugarriak';

  @override
  String get aiProviderLabel => 'AA hornitzailea';

  @override
  String get aiGoogleSettingsDescription =>
      'AI funtzioek hizkuntza naturaleko deskribapenetan oinarritutako filmak eta serieak aurkitzeko aukera ematen dute. Kosturik gabe erabiltzeko, doako gako bat lor dezakezu Google AI Studio-n (txartelik gabe).';

  @override
  String get aiGoogleGetApiKeyButton => 'Lortu gakoa Google AI Studio-n';

  @override
  String get aiGoogleApiKeyLabel => 'Google AI Studio API gakoa';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'adib. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Ziur Google AI Studio API gakoa gailu honetatik ezabatu nahi duzula?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'AI funtzioek hizkuntza naturaleko deskribapenetan eta tresna adimentsuagoetan oinarritutako filmak eta serieak aurki ditzakezu. Horiek erabiltzeko, doako gako bat lor dezakezu OpenRouter-en (ez da txartelik behar).';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Lortu gakoa OpenRouter-en';

  @override
  String get aiOpenRouterApiKeyLabel => 'OpenRouter API gakoa';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-edo-v1-...';

  @override
  String get aiSaveKeyButton => 'Gorde tekla';

  @override
  String get aiDeleteKeyButton => 'Ezabatu';

  @override
  String get aiKeySaved => 'Behar bezala gorde da API gakoa';

  @override
  String get aiKeyCleared => 'Kendu da API gakoa';

  @override
  String get aiStatusNotConfigured => 'API gakoa ez dago konfiguratuta';

  @override
  String get aiModelLabel => 'AA eredua';

  @override
  String get aiModelHelper =>
      'Hautatu bilaketa eta itzulpenetarako erabiliko den eredua. Doako ereduek ez dute krediturik kontsumitzen.';

  @override
  String get aiThinkingLabel => 'Pentsamendu maila';

  @override
  String get aiThinkingHelper =>
      'Ereduaren arrazoiketa-sakonera kontrolatzen du. Maila altuagoek kalitatea hobetzen dute, baina denbora gehiago behar dezakete.';

  @override
  String get aiThinkingLow => 'Baxua';

  @override
  String get aiThinkingMedium => 'Ertaina';

  @override
  String get aiThinkingHigh => 'Altua';

  @override
  String get aiOpenRouterModelFreeLabel => 'Doakoa (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automatikoa (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Eredu pertsonalizatua...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'adib. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Ezabatu';

  @override
  String get aiDeleteConfirmTitle => 'Ezabatu API gakoa';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Ziur API gakoa ezabatu nahi duzula? Kontuan izan OpenRouter-ek ez dizula gakoa kontsultatzen uzten behin sortuta eta beste bat sortu beharko duzula gordeta ez baduzu.';

  @override
  String get searchTimeout =>
      'Bilaketa luzeegia izan da erantzuteko. Saiatu berriro.';

  @override
  String get aiSearchTimeout =>
      'AI bilaketak luzeegia hartu du. Saiatu deskribapen ez hain zehatza edo laburrago batekin.';

  @override
  String get aiSearchError =>
      'Errore bat gertatu da AI bilaketan. Saiatu berriro.';

  @override
  String get aiTranslationTimeout =>
      'AI itzulpenak denbora gehiegi behar izan du erantzuteko. Saiatu berriro geroago edo aldatu eredua.';

  @override
  String get aiTranslationError =>
      'Errore bat gertatu da AI itzulpenean. Saiatu berriro.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'APIaren denbora-muga gainditu da. Itxaron $seconds segundo berriro saiatu aurretik.';
  }

  @override
  String get aiRateLimitGeneric =>
      'APIaren denbora-muga gainditu da. Itxaron une bat berriro saiatu aurretik.';

  @override
  String get signInWithGoogle => 'Hasi saioa Google-rekin';

  @override
  String get loginSubtitle =>
      'Hasi saioa zure zerrendak eta balorazioak gorde eta sinkronizatzeko.';

  @override
  String get googleSignInButton => 'Jarraitu Google-rekin';

  @override
  String get tmdbAccount => 'TMDb kontua';

  @override
  String get tmdbImport => 'TMDb inportazioa';

  @override
  String get tmdbImportScreenTitle => 'TMDb inportazioa';

  @override
  String get tmdbImportScreenHeader => 'Inportatu zure TMDb datuak';

  @override
  String get tmdbImportScreenBody =>
      'Zure TMDb kontutik zure jarraipen zerrendak eta balorazioak inporta ditzakezu MovieScout kontura. TMDb-n saioa hasi beharko duzu. Inportazioa amaitutakoan, TMDb saioa automatikoki itxiko da.';

  @override
  String get tmdbImportStartButton => 'Hasi inportazioa';

  @override
  String get tmdbImportSuccess => 'Datuak ondo inportatu dira!';

  @override
  String get tmdbImportDownloadingWatchlist =>
      'Jarraipen zerrenda deskargatzen...';

  @override
  String get tmdbImportDownloadingRateslist => 'Iritziak deskargatzen...';

  @override
  String get tmdbImportDownloadingEpisodes => 'Atal baloratuak deskargatzen...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count izenburuak jarraipen-zerrendan';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count balore balioetsiak';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count atal baloratu dira';
  }

  @override
  String get tmdbImportUploadTitle => 'Kontuaren sinkronizazioa';

  @override
  String get tmdbImportUploading => 'Zure kontura kargatzen...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count elementu zure kontuan kargatu dira';
  }

  @override
  String get tmdbImportError => 'Errore bat gertatu da datuak inportatzean';

  @override
  String get tmdbImportConsentText =>
      'Inportazioak modu seguruan gehituko ditu zure TMDb zerrendak eta balorazioak MovieScout kontuan.';

  @override
  String get loginConsentText =>
      'Saioa hasita, zure datuak MovieScout zerbitzarietan gordetzea onartzen duzu gailuen artean sinkronizatzeko, gure';

  @override
  String get termsOfService => 'zerbitzu baldintzak';

  @override
  String get andThe => 'eta du';

  @override
  String get deleteAccount => 'Ezabatu kontua';

  @override
  String get deleteAccountConfirmTitle => 'Ezabatu kontua';

  @override
  String get deleteAccountConfirmMessage =>
      'Ziur zure kontua ezabatu nahi duzula? Ekintza hau itzulezina da eta zure zerrenda eta datu guztiak betiko ezabatuko ditu.';

  @override
  String get deleteAccountSuccess => 'Zure kontua behar bezala ezabatu da';

  @override
  String get deleteAccountError => 'Errore bat gertatu da kontua ezabatzean';

  @override
  String get comments => 'Iruzkinak';

  @override
  String get addComment => 'Gehitu iruzkina';

  @override
  String get editComment => 'Editatu iruzkina';

  @override
  String get deleteComment => 'Ezabatu iruzkina';

  @override
  String get writeComment => 'Idatzi iruzkin bat...';

  @override
  String get noCommentsYet => 'Ez dago iruzkinik oraindik';

  @override
  String get signInToComment => 'Saioa hasi behar duzu iruzkin bat gehitzeko.';

  @override
  String get deleteCommentConfirm => 'Ziur zure iruzkina ezabatu nahi duzula?';

  @override
  String get save => 'Gorde';

  @override
  String get you => 'Zu';

  @override
  String get followingTab => 'Jarraitzen';

  @override
  String get users => 'Erabiltzaileak';

  @override
  String get user => 'Erabiltzailea';

  @override
  String get follow => 'Jarraitu';

  @override
  String get following => 'Jarraitzen';

  @override
  String get unfollow => 'Jarraitzeari utzi';

  @override
  String get latestRatedTitles => 'Baloratutako azken izenburuak';

  @override
  String get emptyFollowingList =>
      'Oraindik ez duzu erabiltzailerik jarraitzen.';

  @override
  String get emptyFollowingSearchHint =>
      'Bilatu erabiltzaileak haiei jarraitzeko eta haien jarduera ikusteko.';

  @override
  String get searchUsers => 'Erabiltzaileak bilatu';

  @override
  String get searchUsersPlaceholder => 'Erabiltzaile bat bilatu...';

  @override
  String get noUsersFound => 'Ez da erabiltzailerik aurkitu';

  @override
  String get networkErrorMessage =>
      'Ezin izan da zerbitzariarekin konektatu. Egiaztatu Interneteko konexioa.';

  @override
  String get publicProfileTitle => 'Profil publikoa';

  @override
  String get publicProfileSubtitle =>
      'Aktibatu zure profil publikoa ikusten ari zarena komunitatearekin partekatzeko';

  @override
  String get privateProfileMessage => 'Profil hau pribatua da';

  @override
  String get enablePublicProfileBanner =>
      'Aktibatu zure profil publikoa ikusten ari zarena komunitatearekin partekatzeko. Ezarpenetatik desaktiba daiteke.';

  @override
  String get enablePublicProfileButton => 'Aktibatu profil publikoa';

  @override
  String get noWatchingNowTitles => 'Ez dago titulurik ikusten orain';

  @override
  String get noRatedTitles => 'Ez dago baloratutako titulurik';

  @override
  String get communityTabTitle => 'Komunitatearen fitxa';

  @override
  String get communityTabSubtitle =>
      'Erakutsi komunitatearen fitxa nabigazio-barran';

  @override
  String get emptyFollowingCommunityHint =>
      'Fitxa hau ezarpenetatik ezkutatu dezakezu erabiltzen ez baduzu.';

  @override
  String get shareAppCommunityPrompt =>
      'Partekatu MovieScout zure ezagunekin eta hasi zure komunitatea sortzen.';

  @override
  String get shareAppButton => 'Partekatu MovieScout';

  @override
  String get shareAppMessage =>
      'Batu MovieScout-era filmak eta sailak ezagutzeko eta partekatzeko!';

  @override
  String get shareAppGooglePlay => 'Instalatu Google Play-n:';

  @override
  String get settingsSectionPreferences => 'Edukiaren hobespenak';

  @override
  String get settingsSectionNotifications => 'Jakinarazpenak';

  @override
  String get settingsSectionCommunity => 'Komunitatea eta profila';

  @override
  String get settingsSectionTools => 'Tresnak eta funtzioak';

  @override
  String get settingsSectionData => 'Datuak eta inportazioa';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Erabilgarritasun-alertak aktibo';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Erabilgarritasun-alertak desgaituta';

  @override
  String get settingsNotifySeasonComplete =>
      'Denboraldi osoa dagoenean jakinarazten du';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Lehen atala estreinatzean bakarrik jakinarazten du';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataforma hautatuta';
  }

  @override
  String get settingsProvidersNone => 'Ez dago plataformarik hautatuta';

  @override
  String get settingsAiConfigured => 'API gakoa konfiguratuta';

  @override
  String get settingsAiNotConfigured => 'API gakorik gabe';

  @override
  String get settingsProfilePublic => 'Komunitatearentzat ikusgai';

  @override
  String get settingsProfilePrivate => 'Profil pribatua';

  @override
  String get settingsCommunityVisible => 'Beheko barran ikusgai';

  @override
  String get settingsCommunityHidden => 'Ezkutuan';

  @override
  String get settingsEditVisible => 'Fitxetan ikusgai';

  @override
  String get settingsEditHidden => 'Ezkutuan';

  @override
  String get settingsImdbSubtitle =>
      'CSV fitxategia (jarraipen-zerrenda eta iritziak)';

  @override
  String get settingsTmdbSubtitle => 'Jarraipen-zerrenda eta iritziak';

  @override
  String get settingsDeleteAccountSubtitle => 'Ekintza itzulezina';

  @override
  String get understood => 'Ulertuta';

  @override
  String get settingsInfoProvidersTitle => 'Eduki-plataformak';

  @override
  String get settingsInfoProvidersIntro =>
      'Nola erabiltzen ditu MovieScout-ek zure plataformak?';

  @override
  String get settingsInfoProvidersItem1Title => 'Erabilgarritasun-alertak';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout-ek aldizka eguneratzen du zure zerrendako titulu bakoitza TMDb-tik (JustWatch-en datuekin) non emititzen den jakiteko. Hemen hautatutako plataformaren batean badago, jakinaraziko dizu.';

  @override
  String get settingsInfoProvidersItem2Title => 'Bilaketetako iragazkia';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Iragazi katalogoa zure harpidetza aktiboekin ikus dezakezuna bakarrik ikusteko.';

  @override
  String get settingsInfoProvidersItem3Title => 'Eskualdeko katalogoa';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'Erabilgarritasuna automatikoki egokitzen da ezarpenetan hautatutako herrialdera.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Nola funtzionatzen dute jakinarazpenek?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Erabilgarritasun-alerta automatikoak';

  @override
  String get settingsInfoNotificationsItem1Title => 'Zerrendako estreinaldiak';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Jaso jakinarazpen bat zure jarraipen-zerrendako titulu bat hautatutako plataformetan erabilgarri dagoenean.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Serieen denboraldi berriak';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Lehenetsita lehen atalarekin jakinarazten dugu. \'Denboraldi osoa\' aktibatuta, atal guztiak emititu arte itxaroten da.';

  @override
  String get settingsInfoNotificationsItem3Title => 'Hondoko egiaztapenak';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout-ek aldizka eta modu isilean egiaztatzen ditu berritasunak bateria gastatu gabe.';

  @override
  String get settingsInfoAiTitle => 'Adimen Artifiziala';

  @override
  String get settingsInfoAiIntro =>
      'Itzulpenen eta tituluen bilaketen hobekuntzak';

  @override
  String get settingsInfoAiItem1Title => 'Testuinguruko itzulpenak';

  @override
  String get settingsInfoAiItem1Desc =>
      'Sinopsien eta tituluen itzulpen naturalak sortzen ditu zure hizkuntzan erabilgarri ez daudenean.';

  @override
  String get settingsInfoAiItem2Title => 'Bilaketa adimenduna';

  @override
  String get settingsInfoAiItem2Desc =>
      'Bilatu filmak eszenak edo argumentuak deskribatuz titulua gogoratzen ez baduzu ere.';

  @override
  String get settingsInfoAiItem3Title => 'Gako pribatu eta segurua';

  @override
  String get settingsInfoAiItem3Desc =>
      'Zure API gakoa zure gailuan bakarrik gordetzen da modu seguru eta pribatuan.';

  @override
  String get settingsInfoAiNote =>
      'Garrantzitsua: Doako IA ereduek erantzun-denbora motelagoak edo aldi baterako mugak izan ditzakete.';

  @override
  String get settingsInfoProfileTitle => 'Profil Publikoa eta Komunitatea';

  @override
  String get settingsInfoProfileIntro => 'MovieScout-en alderdi soziala';

  @override
  String get settingsInfoProfileItem1Title => 'Partekatu zure jarduera';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Beste erabiltzaileei zure profila aurkitzeko eta ikusten eta baloratzen duzuna ikusteko aukera ematen die.';

  @override
  String get settingsInfoProfileItem2Title => 'Pribatutasuna bermatuta';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Profil pribatura alda dezakezu nahi duzunean. Tituluak eta balorazioak bakarrik partekatzen dira, inoiz ez datu pertsonalak.';

  @override
  String get settingsInfoProfileItem3Title => 'Komunitatearen fitxa';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Erakutsi edo ezkutatu komunitatearen fitxa beheko barran zure hobespenen arabera.';

  @override
  String get settingsInfoEditTitle => 'Lankidetza eta edizioa TMDbn';

  @override
  String get settingsInfoEditIntro =>
      'Lagundu datu-base librea handitzen eta informazioa hobetzen.';

  @override
  String get settingsInfoEditItem1Title => 'Fitxatik zuzeneko sarbidea';

  @override
  String get settingsInfoEditItem1Desc =>
      'Arkatz ikono bat erakusten du filmen eta telesailen fitxetan, TMDb-ko edizio orrira zuzenean joateko.';

  @override
  String get settingsInfoEditItem2Title => 'Komunitatea eta datu irekiak';

  @override
  String get settingsInfoEditItem2Desc =>
      'MovieScout-eko informazio guztia The Movie Database (TMDb)-tik dator, komunitateak mantendutako proiektu kolaboratiboa.';

  @override
  String get settingsInfoEditItem3Title => 'Edukiak eta itzulpenak hobetzea';

  @override
  String get settingsInfoEditItem3Desc =>
      'Edozein hizkuntzatan izenburuak, sinopsiak eta xehetasunak gehitu edo zuzendu ditzakezu.';

  @override
  String get settingsInfoEditNote =>
      'TMDb-n edukia editatzeko themoviedb.org webgunean doako kontu batekin saioa hasi besterik ez duzu behar.';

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
  String get discoveryDurationShort => 'Film motzak (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Film laburrak (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Zure plataformetan soilik eskuragarri';

  @override
  String get noProvidersSelectedPrompt =>
      'Hautatu zure plataformak orain eskuragarri dauden izenburuak soilik ikusteko.';

  @override
  String get emptyWatchlistTitle => 'Zure zerrenda hutsik dago';

  @override
  String get emptyWatchlistMessage =>
      'Gorde geroago ikusi nahi dituzun film eta telesailak eskura izateko.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Hasi saioa zure zerrenda gorde eta gailu guztietan sinkronizatzeko.';

  @override
  String get emptySearchTitle => 'Emaitzarik ez';

  @override
  String get emptySearchMessage =>
      'Ez da bat datorren izenburu edo pertsonarik aurkitu. Egiaztatu ortografia edo probatu beste hitz batzuekin.';

  @override
  String get emptyDiscoveryTitle => 'Ez da izenbururik aurkitu';

  @override
  String get emptyDiscoveryMessage =>
      'Ez dago hautatutako iragazki guztiak betetzen dituen izenbururik. Saiatu iragazkiak aldatzen edo kentzen.';

  @override
  String get emptyRatesMessage =>
      'Baloratu ikusitako film eta telesailak zer iruditu zaizkizun gogoratzeko eta gomendio hobeak jasotzeko.';

  @override
  String get emptyFollowingGuestTitle => 'Konektatu komunitatearekin';

  @override
  String get emptyFollowingGuestMessage =>
      'Hasi saioa beste erabiltzaile batzuei jarraitzeko, zer ikusten duten ikusteko eta balorazioak partekatzeko.';

  @override
  String get existingTranslation => 'Dagoen itzulpena';

  @override
  String otherTranslations(Object count) {
    return 'Beste itzulpen batzuk ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Oraindik ez dago $language hizkuntzarako prompt optimizaturik (ingelesa erabiliko da).';
  }

  @override
  String get aiPromptRequestButton => 'Eskatu';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] IA itzulpen-prompt eskaera: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Kaixo,\n\n$language ($code) hizkuntzarako IA bidezko itzulpen-prompt optimizatu bat eskatu nahi nuke.\n\nBehar izanez gero, hizkuntza honetako prompta idazten edo berrikusten laguntzeko ere prest nago.';
  }

  @override
  String get applyTranslationToTmdb => 'Ireki TMDb-n eta bete';

  @override
  String get tmdbEditPageTitle => 'Editatu TMDb-n';

  @override
  String get tmdbInjectTranslation => 'Bete eremuak';

  @override
  String get tmdbEditLoginRequired =>
      'Hasi saioa TMDb-n; editatzeko orria kargatzean eremuak automatikoki beteko dira.';

  @override
  String get tmdbTranslationInjected =>
      'Eremuak itzulpenarekin bete dira. Berrikusi eta gorde aldaketak TMDb-n.';

  @override
  String get tmdbFieldsNotFound =>
      'Editatzeko eremuak ez dira hemen detektatu. Ireki itzulpen-eremuak eta sakatu Bete eremuak.';

  @override
  String get sessionExpiredMessage =>
      'Zure saioa ustekabean itxi da. Mesedez, hasi saioa berriro.';

  @override
  String get tmdbSaveTranslation => 'Gorde TMDb-n';

  @override
  String get tmdbSaveButtonNotFound =>
      'Ez da gordetzeko botoia aurkitu orri honetan.';

  @override
  String get emptyNotificationsTitle => 'Jakinarazpenik ez';

  @override
  String get emptyNotificationsMessage =>
      'Zure zerrendako izenburu bat eskuragarri dagoenean edo denboraldi berri bat estreinatzen denean ikusiko dituzu abisuak hemen.';

  @override
  String get emptyRegionsFound => 'Ez da eskualderik aurkitu';

  @override
  String get emptyTranslationsTitle => 'Itzulpenik ez';

  @override
  String get emptyTranslationsMessage =>
      'Ez da izenburu honetarako erregistratutako itzulpenik aurkitu.';

  @override
  String get emptyCreditsTitle => 'Krediturik ez';

  @override
  String get emptyCreditsMessage =>
      'Ez da pertsona honen filmik edo telesailik aurkitu atal honetan.';

  @override
  String get emptyPeopleFound => 'Ez da pertsonarik aurkitu';

  @override
  String get retry => 'Saiatu berriro';

  @override
  String get publicCommentTitle => 'Iruzkin publikoa';

  @override
  String get privateCommentTitle => 'Iruzkin pribatua';

  @override
  String get publicCommentSubtitle => 'Guztiontzat ikusgai';

  @override
  String get privateCommentSubtitle => 'Zuretzat bakarrik ikusgai';

  @override
  String get publicCommentBadge => 'Publikoa';

  @override
  String get privateCommentBadge => 'Pribatua';

  @override
  String get discardChangesTitle => 'Aldaketak baztertu?';

  @override
  String get discardChangesMessage =>
      'Gorde gabeko aldaketak dituzu. Orain irteten bazara, galdu egingo dira.';

  @override
  String get discard => 'Baztertu';

  @override
  String get makeCommentPublic => 'Publiko egin';

  @override
  String get makeCommentPrivate => 'Pribatu egin';

  @override
  String get loginOrDivider => 'edo';

  @override
  String get emailAddressLabel => 'Posta elektronikoa';

  @override
  String get emailAddressHint => 'izena@adibidea.com';

  @override
  String get emailInvalidError =>
      'Sartu baliozko posta elektroniko helbide bat.';

  @override
  String get otpSendCodeButton => 'Jaso kodea posta bidez';

  @override
  String get otpCodeLabel => 'Egiaztapen-kodea';

  @override
  String otpCodeSentMessage(Object email) {
    return '8 digituko kode bat bidali dugu $email helbidera.';
  }

  @override
  String get otpVerifyButton => 'Egiaztatu eta sartu';

  @override
  String get otpResendButton => 'Bidali kodea berriro';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Berriro bidali $seconds s barru';
  }

  @override
  String get otpChangeEmailButton => 'Aldatu posta elektronikoa';

  @override
  String get otpInvalidCodeError => 'Kodea baliogabea da edo iraungi egin da.';

  @override
  String get otpSendFailedError =>
      'Ezin izan da kodea bidali. Saiatu berriro geroago.';

  @override
  String get otpRateLimitError =>
      'Saiakera gehiegi. Itxaron pixka bat berriro saiatu aurretik.';

  @override
  String get editUsernameTitle => 'Erabiltzaile-izena';

  @override
  String get editUsernameHint => 'Beste erabiltzaileek nola ikusiko zaituzten';

  @override
  String get usernameInvalidError =>
      'Sartu baliozko erabiltzaile-izen bat (gehienez 50 karaktere).';

  @override
  String get usernameUpdatedSuccess => 'Erabiltzaile-izena eguneratuta';

  @override
  String get usernameNotSet => 'Ezarri gabe';

  @override
  String otpEmailSubject(Object code) {
    return 'Zure MovieScout sarbide-kodea: $code';
  }

  @override
  String get otpEmailHeading => 'Egiaztapen-kodea';

  @override
  String get otpEmailIntro =>
      'Sartu 8 digituko kode hau MovieScout-en saioa hasteko:';

  @override
  String get otpEmailExpiry =>
      'Kode hau laster iraungiko da. Mezu hau eskatu ez baduzu, ez ikusi egin.';

  @override
  String get otpEmailFooter => 'MovieScout taldea';

  @override
  String get otpEmailMadeIn => '❤️-z egina Bartzelonatik';

  @override
  String get avatarChangeButton => 'Aldatu argazkia';

  @override
  String get avatarRemoveButton => 'Kendu argazkia';

  @override
  String get avatarUpdatedSuccess => 'Profileko argazkia eguneratuta';

  @override
  String get avatarRemovedSuccess => 'Profileko argazkia kenduta';

  @override
  String get avatarUploadError => 'Ezin izan da profileko argazkia eguneratu.';

  @override
  String get avatarTooLargeError =>
      'Irudia handiegia da (gehienez 200 KB konprimitu ondoren).';

  @override
  String get avatarInvalidTypeError =>
      'Irudi-formatu bateraezina. Erabili JPG, PNG edo WebP.';
}
