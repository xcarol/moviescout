// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Galician (`gl`).
class AppLocalizationsGl extends AppLocalizations {
  AppLocalizationsGl([String locale = 'gl']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Descargando detalles';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Obtendo datos do título ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Plataformas de actualización';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Comprobando dispoñibilidade ($progress/$total)...';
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
  String get selectLanguage => 'Seleccione o idioma';

  @override
  String get messageEmptyLogin => 'Inicia sesión en MovieScout';

  @override
  String get searchAiHint => 'Describe a película ou a serie que buscas...';

  @override
  String get searchBarHint => 'Películas, series, persoas...';

  @override
  String get searchAiTooltip => 'Busca intelixente (AI)';

  @override
  String get searchTitle => 'Busca';

  @override
  String get searchPerson => 'buscar alguén';

  @override
  String get gallery => 'Galería';

  @override
  String get searchProvider => 'Atopar unha plataforma';

  @override
  String get trailer => 'Tráiler';

  @override
  String get includeGenres => 'Incluír';

  @override
  String get excludeGenres => 'Excluír';

  @override
  String get pressBackAgainToExit => 'Preme de novo para saír';

  @override
  String get back => 'De volta';

  @override
  String get username => 'Usuario';

  @override
  String get anonymousUser => 'Ningún usuario';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get logout => 'Pechar sesión';

  @override
  String get loginSuccess => 'A sesión comezou con éxito.';

  @override
  String get loginFailed => 'Nome de usuario ou contrasinal incorrectos.';

  @override
  String get logoutSuccess => 'Sesión pechada correctamente.';

  @override
  String get loginToTmdb => 'Inicia sesión en TMDb';

  @override
  String get completeLoginToTmdb => 'Completa o inicio de sesión';

  @override
  String get signInToWatchlist => 'Debes iniciar sesión para engadir títulos.';

  @override
  String get tvShow => 'Serie';

  @override
  String get movie => 'Película';

  @override
  String get select => 'Seleccione';

  @override
  String get imdbImport => 'Importación IMDB';

  @override
  String get imdbImportHint =>
      'Seleccione un ficheiro CSV exportado desde IMDB';

  @override
  String get imdbImportWatchlist => 'Importar para ver';

  @override
  String get imdbImportRateslist => 'Importar comentarios';

  @override
  String get missingDescription => 'Falta descrición';

  @override
  String get flatrateProviders => 'Subscrición';

  @override
  String get rentProviders => 'Aluguer';

  @override
  String get buyProviders => 'Compras';

  @override
  String get freeProviders => 'Gratis';

  @override
  String get adsProviders => 'Con anuncios';

  @override
  String get allTypes => 'Valores';

  @override
  String get movies => 'Películas';

  @override
  String get tvshows => 'Serie';

  @override
  String get miniseries => 'Miniserie';

  @override
  String get collection => 'Colección';

  @override
  String get seeCollection => 'Ver a colección';

  @override
  String get sortAlphabetically => 'Alfabético';

  @override
  String get sortRating => 'Avaliación';

  @override
  String get sortUserRating => 'Valoración (Mia)';

  @override
  String get sortReleaseDate => 'Data de lanzamento';

  @override
  String get sortRuntime => 'Duración';

  @override
  String get sortDateRated => 'Data de valoración';

  @override
  String get sortRelevance => 'Relevancia';

  @override
  String get sortAddedOrder => 'Data engadida';

  @override
  String get genres => 'Xéneros';

  @override
  String get titles => 'Valores';

  @override
  String get rate_date => 'Data de valoración';

  @override
  String get your_rate => 'A túa valoración';

  @override
  String get reset_rate => 'Elimina a túa recensión';

  @override
  String get emptyRates => 'Aínda non valoraches ningún título.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Marca como visto';

  @override
  String get ratedOnly => 'Valorado';

  @override
  String get seenOnly => 'Vistas';

  @override
  String get followingOnly => 'Seguindo';

  @override
  String get watchlistTitle => 'para ver';

  @override
  String get rateslistTitle => 'Valorado';

  @override
  String get yes => 'Si';

  @override
  String get cancel => 'Cancelar';

  @override
  String get originaTitle => 'Título orixinal';

  @override
  String get originalLanguage => 'Lingua orixinal';

  @override
  String get originCountry => 'País';

  @override
  String get defaultScheme => 'Por defecto';

  @override
  String get about => 'Sobre...';

  @override
  String get aboutDescription =>
      'MovieScout é o teu motor de busca de películas e series con datos de TMDb, OMDb e JustWatch.';

  @override
  String get aboutGithub => 'Visita o proxecto en';

  @override
  String get apiDisclaimer =>
      'Este produto usa a API de TMDB, pero non está avalado nin certificado por TMDB.';

  @override
  String get privacyDisclaimerPrefix => 'Consulta o';

  @override
  String get privacyDisclaimer => 'Política de privacidade';

  @override
  String get recommended => 'Recomendado';

  @override
  String get providersTitle => 'Plataformas de contidos';

  @override
  String get providers => 'Plataformas';

  @override
  String get filterByProviders => 'Só dispoñible';

  @override
  String get noProvidersAvailable => 'Non hai plataformas dispoñibles';

  @override
  String get discoverlistTitle => 'Descubrir';

  @override
  String get notReleasedYet => 'Aínda non foi lanzado';

  @override
  String get unknownDuration => 'Duración non especificada.';

  @override
  String get cast => 'Cast';

  @override
  String get crew => 'Equipo técnico';

  @override
  String get seeThemAll => 'Ver todo';

  @override
  String get ratedCredits => 'Créditos valorados';

  @override
  String get birthDate => 'Data de nacemento';

  @override
  String get deathDate => 'Data do falecemento';

  @override
  String get placeOfBirth => 'lugar de nacemento';

  @override
  String get years => 'Anos';

  @override
  String get job => 'Publicación';

  @override
  String get department => 'Departamento';

  @override
  String get watchingNow => 'mirando agora';

  @override
  String get pinLimitReached =>
      'Alcanzaches o límite de 5 títulos establecidos.';

  @override
  String get pin => 'Establecer';

  @override
  String get unpin => 'Desfixo';

  @override
  String get notificationTitle => 'Agora dispoñible!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title agora está dispoñible en $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'Nova tempada!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nova tempada de $title dispoñible o $provider.';
  }

  @override
  String get selectRegion => 'Seleccione a rexión';

  @override
  String get searchRegion => 'Busca unha rexión';

  @override
  String get regionAuto => 'Detección automática (IP)';

  @override
  String get shareLink => 'Compartir';

  @override
  String get director => 'Director';

  @override
  String get creator => 'Creador';

  @override
  String get writer => 'Escritor';

  @override
  String seasonsCount(Object count) {
    return '${count}temp';
  }

  @override
  String get notifications => 'Notificacións';

  @override
  String get notificationsPermissionRequired =>
      'Debes permitir as notificacións na configuración do sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Para recibir notificacións sobre a dispoñibilidade de películas e novas tempadas, debes activar as notificacións na configuración do sistema.';

  @override
  String get openSettings => 'Abra a configuración';

  @override
  String get settings => 'Configuración';

  @override
  String get errorMessageGeneric =>
      'Produciuse un erro. Téntao de novo máis tarde.';

  @override
  String get notificationsHistory => 'Últimas notificacións';

  @override
  String get notifyCompleteSeason => 'Notificar temporada completa';

  @override
  String get episodes => 'Episodios';

  @override
  String get selectSeason => 'Ver as estacións';

  @override
  String seasonLabel(Object count) {
    return 'Tempada $count';
  }

  @override
  String get notifyTitle => 'Notificar novas tempadas';

  @override
  String get notifyMessage =>
      'Queres recibir unha notificación cando se emita unha nova tempada?';

  @override
  String get no => 'Non';

  @override
  String get none => 'Ningún';

  @override
  String get results => 'Resultados';

  @override
  String inRoleContext(Object context) {
    return 'en $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episodio $count';
  }

  @override
  String get edit => 'Editar';

  @override
  String get showEditContent => 'Mostrar botón de edición';

  @override
  String get translations => 'Traducións';

  @override
  String get copiedToClipboard => 'Copiouse o texto no portapapeis';

  @override
  String get close => 'Pechar';

  @override
  String get autoTranslation => 'Tradución automática';

  @override
  String get originalText => 'Texto orixinal';

  @override
  String get addToHomeScreen => 'Engadir á pantalla de inicio';

  @override
  String get shortcutFailed => 'Non se puido engadir o atallo';

  @override
  String get rate => 'Valora';

  @override
  String get watchOn => 'Máis información';

  @override
  String get status => 'Estado';

  @override
  String get enableAiTranslation => 'AI';

  @override
  String get aiSettingsTitle => 'Intelixencia artificial';

  @override
  String get aiSettingsSubtitle =>
      'Busca intelixente e funcións de intelixencia artificial';

  @override
  String get aiProviderLabel => 'Provedor de IA';

  @override
  String get aiGoogleSettingsDescription =>
      'As funcións de IA permítenche atopar películas e series baseadas en descricións en linguaxe natural. Para usalas sen custo, podes obter unha chave gratuíta en Google AI Studio (sen necesidade de tarxeta).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obter clave en Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Clave da API de Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ex. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Estás seguro de que queres eliminar a clave API de Google AI Studio deste dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'As funcións de IA permítenche atopar películas e series baseadas en descricións en linguaxe natural e en ferramentas máis intelixentes. Para usalos, podes obter unha chave gratuíta en OpenRouter (non se precisa ningunha tarxeta).';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obter clave en OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Clave da API de OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-ou-v1-...';

  @override
  String get aiSaveKeyButton => 'Tecla de gardar';

  @override
  String get aiDeleteKeyButton => 'Eliminar';

  @override
  String get aiKeySaved => 'A clave API gardouse correctamente';

  @override
  String get aiKeyCleared => 'Quitouse a chave da API';

  @override
  String get aiStatusNotConfigured => 'A chave da API non está configurada';

  @override
  String get aiModelLabel => 'Modelo de IA';

  @override
  String get aiModelHelper =>
      'Selecciona o modelo a utilizar para procuras e traducións. Os modelos gratuítos non consumen créditos.';

  @override
  String get aiThinkingLabel => 'Nivel de pensamento';

  @override
  String get aiThinkingHelper =>
      'Controla a profundidade de razoamento do modelo. Un nivel máis alto mellora a calidade pero pode tardar máis.';

  @override
  String get aiThinkingLow => 'Baixo';

  @override
  String get aiThinkingMedium => 'Medio';

  @override
  String get aiThinkingHigh => 'Alto';

  @override
  String get aiOpenRouterModelFreeLabel => 'Gratuíto (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automático (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Modelo personalizado...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'ex. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Eliminar';

  @override
  String get aiDeleteConfirmTitle => 'Eliminar a clave API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Estás seguro de que queres eliminar a clave API? Ten en conta que OpenRouter non permite consultar a clave unha vez creada e terás que xerar unha nova se non a tes gardada.';

  @override
  String get searchTimeout =>
      'A busca tardou demasiado en responder. Téntao de novo.';

  @override
  String get aiSearchTimeout =>
      'A busca da intelixencia artificial tardou demasiado. Proba cunha descrición menos específica ou máis breve.';

  @override
  String get aiSearchError =>
      'Produciuse un erro na busca da IA. Téntao de novo.';

  @override
  String get aiTranslationTimeout =>
      'A tradución con IA tardou demasiado en responder. Téntao de novo máis tarde ou cambia de modelo.';

  @override
  String get aiTranslationError =>
      'Produciuse un erro na tradución con IA. Téntao de novo.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Superouse o límite de tempo da API. Agarda $seconds segundos antes de tentalo de novo.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Superouse o límite de tempo da API. Agarda un momento antes de tentalo de novo.';

  @override
  String get signInWithGoogle => 'Inicia sesión con Google';

  @override
  String get loginSubtitle =>
      'Inicia sesión para gardar e sincronizar as túas listas e valoracións.';

  @override
  String get googleSignInButton => 'Continuar con Google';

  @override
  String get tmdbAccount => 'Conta TMDb';

  @override
  String get tmdbImport => 'Importación de TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importación de TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importa os teus datos de TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Podes importar as túas listas de vixilancia e valoracións desde a túa conta de TMDb á túa conta de MovieScout. Deberá iniciar sesión en TMDb. Unha vez completada a importación, a sesión de TMDb pecharase automaticamente.';

  @override
  String get tmdbImportStartButton => 'Iniciar importación';

  @override
  String get tmdbImportSuccess => 'Os datos importáronse correctamente.';

  @override
  String get tmdbImportDownloadingWatchlist =>
      'Descargando a lista de vixilancia...';

  @override
  String get tmdbImportDownloadingRateslist => 'Descargando as críticas...';

  @override
  String get tmdbImportDownloadingEpisodes =>
      'Descargando episodios clasificados...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count títulos na lista de vixilancia';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count valores valorados';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episodios clasificados';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronización da conta';

  @override
  String get tmdbImportUploading => 'Cargando á túa conta...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count elementos cargados na túa conta';
  }

  @override
  String get tmdbImportError => 'Produciuse un erro ao importar os datos';

  @override
  String get tmdbImportConsentText =>
      'A importación engadirá de forma segura as túas listas e valoracións de TMDb á túa conta de MovieScout.';

  @override
  String get loginConsentText =>
      'Ao iniciar sesión, aceptas almacenar os teus datos nos servidores de MovieScout para a sincronización entre dispositivos, de acordo co noso';

  @override
  String get termsOfService => 'condicións de servizo';

  @override
  String get andThe => 'e o';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar conta';

  @override
  String get deleteAccountConfirmMessage =>
      'Estás seguro de que queres eliminar a túa conta? Esta acción é irreversible e eliminará todas as túas listas e datos de forma permanente.';

  @override
  String get deleteAccountSuccess => 'A túa conta foi eliminada correctamente';

  @override
  String get deleteAccountError => 'Produciuse un erro ao eliminar a conta';

  @override
  String get comments => 'Comentarios';

  @override
  String get addComment => 'Engadir comentario';

  @override
  String get editComment => 'Editar comentario';

  @override
  String get deleteComment => 'Eliminar comentario';

  @override
  String get writeComment => 'Escribe un comentario...';

  @override
  String get noCommentsYet => 'Aínda non hai comentarios';

  @override
  String get signInToComment =>
      'Debes iniciar sesión para engadir un comentario.';

  @override
  String get deleteCommentConfirm =>
      'Estás seguro de que queres eliminar o teu comentario?';

  @override
  String get save => 'Gardar';

  @override
  String get you => 'Ti';

  @override
  String get followingTab => 'Seguindo';

  @override
  String get users => 'Usuarios';

  @override
  String get user => 'Usuario';

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'Seguindo';

  @override
  String get unfollow => 'Deixar de seguir';

  @override
  String get latestRatedTitles => 'Últimos títulos valorados';

  @override
  String get emptyFollowingList => 'Aínda non segues a ningún usuario.';

  @override
  String get emptyFollowingSearchHint =>
      'Busca usuarios para segilos e ver a súa actividade.';

  @override
  String get searchUsers => 'Buscar usuarios';

  @override
  String get searchUsersPlaceholder => 'Buscar un usuario...';

  @override
  String get noUsersFound => 'Non se atoparon usuarios';

  @override
  String get networkErrorMessage =>
      'Non se puido conectar co servidor. Comproba a túa conexión a internet.';

  @override
  String get publicProfileTitle => 'Perfil público';

  @override
  String get publicProfileSubtitle =>
      'Activa o teu perfil público para compartir o que ves coa comunidade';

  @override
  String get privateProfileMessage => 'Este perfil é privado';

  @override
  String get enablePublicProfileBanner =>
      'Activa o teu perfil público para compartir o que ves coa comunidade. Pódese desactivar dende a configuración.';

  @override
  String get enablePublicProfileButton => 'Activar perfil público';

  @override
  String get noWatchingNowTitles => 'Non está a ver ningún título agora mesmo';

  @override
  String get noRatedTitles => 'Non hai ningún título valorado';

  @override
  String get communityTabTitle => 'Pestana de comunidade';

  @override
  String get communityTabSubtitle =>
      'Mostra a pestana de comunidade na barra de navegación';

  @override
  String get emptyFollowingCommunityHint =>
      'Podes ocultar esta pestana dende a configuración se non a usas.';

  @override
  String get shareAppCommunityPrompt =>
      'Comparte MovieScout cos teus coñecidos e empeza a crear a túa comunidade.';

  @override
  String get shareAppButton => 'Compartir MovieScout';

  @override
  String get shareAppMessage =>
      'Únete a MovieScout para descubrir e compartir películas e series!';

  @override
  String get shareAppGooglePlay => 'Instálaa en Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferencias de contido';

  @override
  String get settingsSectionNotifications => 'Notificacións';

  @override
  String get settingsSectionCommunity => 'Comunidade e perfil';

  @override
  String get settingsSectionTools => 'Ferramentas e funcións';

  @override
  String get settingsSectionData => 'Datos e importación';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Avisos de dispoñibilidade activos';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Avisos de dispoñibilidade desactivados';

  @override
  String get settingsNotifySeasonComplete =>
      'Avisa cando a tempada estea completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Avisa só cando se estrea o primeiro capítulo';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataformas seleccionadas';
  }

  @override
  String get settingsProvidersNone => 'Ningunha plataforma seleccionada';

  @override
  String get settingsAiConfigured => 'Chave de API configurada';

  @override
  String get settingsAiNotConfigured => 'Sen chave configurada';

  @override
  String get settingsProfilePublic => 'Visible para a comunidade';

  @override
  String get settingsProfilePrivate => 'Perfil privado';

  @override
  String get settingsCommunityVisible => 'Visible na barra inferior';

  @override
  String get settingsCommunityHidden => 'Oculta';

  @override
  String get settingsEditVisible => 'Visibles nas fichas';

  @override
  String get settingsEditHidden => 'Ocultos';

  @override
  String get settingsImdbSubtitle =>
      'Ficheiro CSV (lista de seguimento e valoracións)';

  @override
  String get settingsTmdbSubtitle => 'Lista de seguimento e valoracións';

  @override
  String get settingsDeleteAccountSubtitle => 'Acción irreversible';

  @override
  String get understood => 'Entendido';

  @override
  String get settingsInfoProvidersTitle => 'Plataformas de contidos';

  @override
  String get settingsInfoProvidersIntro =>
      'Como utiliza MovieScout as túas plataformas?';

  @override
  String get settingsInfoProvidersItem1Title => 'Avisos de dispoñibilidade';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout actualiza periodicamente cada título da túa lista dende TMDb (con datos de JustWatch) para saber onde se emite. Se coincide con algunha das plataformas que marcaches aquí, avísate.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro nas procuras';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtra rapidamente o catálogo para ver só o contido dispoñible coas túas subscricións activas.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catálogo rexional';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'A dispoñibilidade adáptase automaticamente ao país seleccionado na configuración.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Como funcionan as notificacións?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Avisos automáticos de dispoñibilidade';

  @override
  String get settingsInfoNotificationsItem1Title => 'Estreas na lista';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Recibe un aviso cando un título da túa lista pase a estar dispoñible nas túas plataformas seleccionadas.';

  @override
  String get settingsInfoNotificationsItem2Title => 'Novas tempadas de series';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Por defecto avisamos co primeiro capítulo. Se activas \'Tempada completa\', o aviso agarda a emisión de todos os episodios.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Comprobacións en segundo plano';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout comproba as novidades periodicamente de forma silenciosa e sen gastar batería.';

  @override
  String get settingsInfoAiTitle => 'Intelixencia Artificial';

  @override
  String get settingsInfoAiIntro =>
      'Melloras na procura e tradución de títulos';

  @override
  String get settingsInfoAiItem1Title => 'Traducións contextuais';

  @override
  String get settingsInfoAiItem1Desc =>
      'Xera traducións naturais de sinopses e títulos adaptadas ao ton cinematográfico cando non estean dispoñibles no teu idioma.';

  @override
  String get settingsInfoAiItem2Title => 'Procura intelixente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Atopa películas describindo escenas ou argumentos aínda que non te acordes do título.';

  @override
  String get settingsInfoAiItem3Title => 'Chave privada e segura';

  @override
  String get settingsInfoAiItem3Desc =>
      'A túa chave de API gárdase exclusivamente no teu dispositivo de forma segura e privada.';

  @override
  String get settingsInfoAiNote =>
      'Importante: Os modelos gratuítos de IA poden ter tempos de resposta máis lentos ou límites temporais de peticións.';

  @override
  String get settingsInfoProfileTitle => 'Perfil Público e Comunidade';

  @override
  String get settingsInfoProfileIntro => 'A dimensión social de MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Comparte a túa actividade';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permite que outros usuarios atopen o teu perfil, sígante e vexan o que estás a ver e as túas valoracións.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacidade garantida';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Podes cambiar a modo privado cando queiras. Só se comparten títulos e valoracións, nunca datos persoais.';

  @override
  String get settingsInfoProfileItem3Title => 'Pestana de comunidade';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Amosa ou oculta a pestana de comunidade na barra de navegación inferior segundo as túas preferencias.';

  @override
  String get settingsInfoEditTitle => 'Colaboración e edición en TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Axuda a facer medrar a base de datos libre e a mellorar a información.';

  @override
  String get settingsInfoEditItem1Title => 'Acceso directo dende a ficha';

  @override
  String get settingsInfoEditItem1Desc =>
      'Amosa unha icona de lapis nas fichas de filmes e series para acceder directamente á súa páxina de edición.';

  @override
  String get settingsInfoEditItem2Title => 'Comunidade e datos abertos';

  @override
  String get settingsInfoEditItem2Desc =>
      'Toda a información de MovieScout provén de The Movie Database (TMDb), un proxecto colaborativo mantido pola comunidade.';

  @override
  String get settingsInfoEditItem3Title => 'Mellora de contidos e traducións';

  @override
  String get settingsInfoEditItem3Desc =>
      'Podes engadir ou corrixir títulos, sinopses e detalles en calquera idioma para beneficio de todos.';

  @override
  String get settingsInfoEditNote =>
      'Para editar contido en TMDb só precisas iniciar sesión cunha conta gratuíta en themoviedb.org.';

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
  String get discoveryDurationShort => 'Películas curtas (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Curtametraxes (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Só dispoñibles nas túas plataformas';

  @override
  String get noProvidersSelectedPrompt =>
      'Selecciona as túas plataformas para ver só títulos dispoñibles agora.';

  @override
  String get emptyWatchlistTitle => 'A túa lista está baleira';

  @override
  String get emptyWatchlistMessage =>
      'Garda os filmes e series que queiras ver para telos sempre a man.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Inicia sesión para gardar a túa lista e sincronizala en todos os teus dispositivos.';

  @override
  String get emptySearchTitle => 'Sen resultados';

  @override
  String get emptySearchMessage =>
      'Non se atopou ningún título ou persoa que coincida. Revisa a ortografía ou proba outra busca.';

  @override
  String get emptyDiscoveryTitle => 'Ningún título atopado';

  @override
  String get emptyDiscoveryMessage =>
      'Non hai títulos que cumpran todos os filtros seleccionados. Proba a cambiar ou quitar algún filtro.';

  @override
  String get emptyRatesMessage =>
      'Valora os filmes e series que viches para lembrar o que che pareceron e recibir mellores recomendacións.';

  @override
  String get emptyFollowingGuestTitle => 'Conéctate coa comunidade';

  @override
  String get emptyFollowingGuestMessage =>
      'Inicia sesión para seguir a outros usuarios, descubrir o que ven e compartir valoracións.';

  @override
  String get existingTranslation => 'Tradución existente';

  @override
  String otherTranslations(Object count) {
    return 'Outras traducións ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Aínda non hai un prompt optimizado para $language (usarase o inglés).';
  }

  @override
  String get aiPromptRequestButton => 'Solicitar';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Solicitude de prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Ola,\n\nGustaríame solicitar un prompt de tradución con IA optimizado para $language ($code).\n\nSe o precisades, tamén me ofrezo a colaborar na redacción ou revisión do prompt neste idioma.';
  }

  @override
  String get applyTranslationToTmdb => 'Abrir en TMDb e encher';

  @override
  String get tmdbEditPageTitle => 'Editar en TMDb';

  @override
  String get tmdbInjectTranslation => 'Encher campos';

  @override
  String get tmdbEditLoginRequired =>
      'Inicia sesión en TMDb; os campos encheranse automaticamente ao cargar a páxina de edición.';

  @override
  String get tmdbTranslationInjected =>
      'Campos enchidos coa tradución. Revísaos e garda os cambios en TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Non se detectaron os campos de edición aquí. Abre os campos de tradución e preme Encher campos.';

  @override
  String get sessionExpiredMessage =>
      'A túa sesión pechouse de xeito inesperado. Por favor, inicia sesión de novo.';

  @override
  String get tmdbSaveTranslation => 'Gardar en TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Non se atopou o botón de gardar nesta páxina.';

  @override
  String get emptyNotificationsTitle => 'Sen notificacións';

  @override
  String get emptyNotificationsMessage =>
      'Aquí verás os avisos cando algún título da túa lista estea dispoñible ou se estree unha nova tempada.';

  @override
  String get emptyRegionsFound => 'Ningunha rexión atopada';

  @override
  String get emptyTranslationsTitle => 'Sen traducións';

  @override
  String get emptyTranslationsMessage =>
      'Non se atopou ningunha tradución rexistrada para este título.';

  @override
  String get emptyCreditsTitle => 'Sen créditos';

  @override
  String get emptyCreditsMessage =>
      'Non hai ningún filme nin serie rexistrada para esta persoa neste apartado.';

  @override
  String get emptyPeopleFound => 'Ningunha persoa atopada';

  @override
  String get retry => 'Reintentar';

  @override
  String get publicCommentTitle => 'Comentario público';

  @override
  String get privateCommentTitle => 'Comentario privado';

  @override
  String get publicCommentSubtitle => 'Visible para todos';

  @override
  String get privateCommentSubtitle => 'Só visible para ti';

  @override
  String get publicCommentBadge => 'Público';

  @override
  String get privateCommentBadge => 'Privado';

  @override
  String get discardChangesTitle => 'Descartar os cambios?';

  @override
  String get discardChangesMessage =>
      'Tes cambios sen gardar. Se saes agora, perderanse.';

  @override
  String get discard => 'Descartar';

  @override
  String get makeCommentPublic => 'Facer público';

  @override
  String get makeCommentPrivate => 'Facer privado';

  @override
  String get loginOrDivider => 'ou';

  @override
  String get emailAddressLabel => 'Correo electrónico';

  @override
  String get emailAddressHint => 'nome@exemplo.com';

  @override
  String get emailInvalidError => 'Introduce un correo electrónico válido.';

  @override
  String get otpSendCodeButton => 'Recibir un código por correo';

  @override
  String get otpCodeLabel => 'Código de verificación';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Enviamos un código de 8 díxitos a $email.';
  }

  @override
  String get otpVerifyButton => 'Verificar e entrar';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Cambiar correo';

  @override
  String get otpInvalidCodeError => 'O código non é válido ou caducou.';

  @override
  String get otpSendFailedError =>
      'Non se puido enviar o código. Téntao de novo máis tarde.';

  @override
  String get otpRateLimitError =>
      'Fixeches demasiados intentos. Agarda un pouco antes de volver tentalo.';

  @override
  String get editUsernameTitle => 'Nome de usuario';

  @override
  String get editUsernameHint => 'Como te verán outros usuarios';

  @override
  String get usernameInvalidError =>
      'Introduce un nome de usuario válido (máx. 50 caracteres).';

  @override
  String get usernameUpdatedSuccess => 'Nome de usuario actualizado';

  @override
  String get usernameNotSet => 'Sen definir';

  @override
  String otpEmailSubject(Object code) {
    return 'O teu código de acceso a MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Código de verificación';

  @override
  String get otpEmailIntro =>
      'Introduce este código de 8 díxitos en MovieScout para iniciar sesión:';

  @override
  String get otpEmailExpiry =>
      'Este código caducará pronto. Se non solicitaches este correo, podes ignoralo.';

  @override
  String get otpEmailFooter => 'O equipo de MovieScout';

  @override
  String get otpEmailMadeIn => 'Feito con ❤️ desde Barcelona';

  @override
  String get avatarChangeButton => 'Cambiar foto';

  @override
  String get avatarRemoveButton => 'Eliminar foto';

  @override
  String get avatarUpdatedSuccess => 'Foto de perfil actualizada';

  @override
  String get avatarRemovedSuccess => 'Foto de perfil eliminada';

  @override
  String get avatarUploadError => 'Non se puido actualizar a foto de perfil.';

  @override
  String get avatarTooLargeError =>
      'A imaxe é demasiado grande (máx. 200 KB despois de comprimir).';

  @override
  String get avatarInvalidTypeError =>
      'Formato de imaxe non compatible. Usa JPG, PNG ou WebP.';
}
