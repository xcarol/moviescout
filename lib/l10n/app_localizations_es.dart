// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Descargando Detalles';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Obteniendo datos de títulos ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Actualizando Plataformas';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Comprobando disponibilidad ($progress/$total)...';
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
  String get selectLanguage => 'Selecciona el idioma';

  @override
  String get messageEmptyLogin => 'Iniciar sesión en MovieScout';

  @override
  String get searchAiHint => 'Describe la película o serie que buscas...';

  @override
  String get searchBarHint => 'Películas, series, personas...';

  @override
  String get searchAiTooltip => 'Búsqueda Inteligente (IA)';

  @override
  String get searchTitle => 'Búsqueda';

  @override
  String get searchPerson => 'Busca a alguien';

  @override
  String get gallery => 'Galería';

  @override
  String get searchProvider => 'Busca una plataforma';

  @override
  String get trailer => 'Tráiler';

  @override
  String get includeGenres => 'Incluir';

  @override
  String get excludeGenres => 'Excluir';

  @override
  String get pressBackAgainToExit => 'Presiona de nuevo para salir';

  @override
  String get back => 'Atrás';

  @override
  String get username => 'Usuario';

  @override
  String get anonymousUser => 'Sin usuario';

  @override
  String get loginTitle => 'Inicio de sesión';

  @override
  String get login => 'Inicia sesión';

  @override
  String get logout => 'Cierra sesión';

  @override
  String get loginSuccess => 'Sesión iniciada correctamente.';

  @override
  String get loginFailed => 'Usuario o contraseña incorrectos.';

  @override
  String get logoutSuccess => 'Sesión cerrada correctamente.';

  @override
  String get loginToTmdb => 'Inicia sesión en TMDb';

  @override
  String get completeLoginToTmdb => 'Completa el inicio de sesión';

  @override
  String get signInToWatchlist =>
      'Es necesario iniciar sesión para añadir títulos.';

  @override
  String get tvShow => 'Serie';

  @override
  String get movie => 'Película';

  @override
  String get select => 'Selecciona';

  @override
  String get imdbImport => 'Importación de IMDB';

  @override
  String get imdbImportHint => 'Selecciona un archivo CSV exportado de IMDB';

  @override
  String get imdbImportWatchlist => 'Importar Para Ver';

  @override
  String get imdbImportRateslist => 'Importar Valoraciones';

  @override
  String get missingDescription => 'Falta la descripción';

  @override
  String get flatrateProviders => 'Suscripción';

  @override
  String get rentProviders => 'Alquiler';

  @override
  String get buyProviders => 'Compra';

  @override
  String get freeProviders => 'Gratis';

  @override
  String get adsProviders => 'Con anuncios';

  @override
  String get allTypes => 'Títulos';

  @override
  String get movies => 'Películas';

  @override
  String get tvshows => 'Series';

  @override
  String get miniseries => 'Miniseries';

  @override
  String get collection => 'Colección';

  @override
  String get seeCollection => 'Ver la colección';

  @override
  String get sortAlphabetically => 'Alfabético';

  @override
  String get sortRating => 'Valoración';

  @override
  String get sortUserRating => 'Valoración (Mía)';

  @override
  String get sortReleaseDate => 'Fecha de estreno';

  @override
  String get sortRuntime => 'Duración';

  @override
  String get sortDateRated => 'Fecha de valoración';

  @override
  String get sortRelevance => 'Relevancia';

  @override
  String get sortAddedOrder => 'Fecha de adición';

  @override
  String get genres => 'Géneros';

  @override
  String get titles => 'Títulos';

  @override
  String get rate_date => 'Fecha de valoración';

  @override
  String get your_rate => 'Tu valoración';

  @override
  String get reset_rate => 'Elimina tu valoración';

  @override
  String get emptyRates => 'Todavía no has valorado ningún título.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Marcar como visto';

  @override
  String get ratedOnly => 'Valoradas';

  @override
  String get seenOnly => 'Vistas';

  @override
  String get followingOnly => 'Siguiendo';

  @override
  String get watchlistTitle => 'Por ver';

  @override
  String get rateslistTitle => 'Valoradas';

  @override
  String get yes => 'Sí';

  @override
  String get cancel => 'Cancela';

  @override
  String get originaTitle => 'Título original';

  @override
  String get originalLanguage => 'Idioma original';

  @override
  String get originCountry => 'País';

  @override
  String get defaultScheme => 'Por defecto';

  @override
  String get about => 'Sobre...';

  @override
  String get aboutDescription =>
      'MovieScout es tu buscador de películas y series con datos de TMDb, OMDb y JustWatch.';

  @override
  String get aboutGithub => 'Visita el proyecto en ';

  @override
  String get apiDisclaimer =>
      'Este producto utiliza la API de TMDB, pero no está avalado ni certificado por TMDB.';

  @override
  String get privacyDisclaimerPrefix => 'Consulta la ';

  @override
  String get privacyDisclaimer => 'política de privacidad';

  @override
  String get recommended => 'Recomendados';

  @override
  String get providersTitle => 'Plataformas de contenido';

  @override
  String get providers => 'Platforms';

  @override
  String get filterByProviders => 'Solo disponibles';

  @override
  String get noProvidersAvailable => 'No hay plataformas disponibles';

  @override
  String get discoverlistTitle => 'Descubre';

  @override
  String get notReleasedYet => 'Todavia no se ha estrenado';

  @override
  String get unknownDuration => 'Duración no especificada.';

  @override
  String get cast => 'Elenco';

  @override
  String get crew => 'Equipo técnico';

  @override
  String get seeThemAll => 'Ver todo';

  @override
  String get ratedCredits => 'Creditos valorados';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get deathDate => 'Fecha de defunción';

  @override
  String get placeOfBirth => 'Lugar de nacimiento';

  @override
  String get years => 'Años';

  @override
  String get job => 'Cargo';

  @override
  String get department => 'Departamento';

  @override
  String get watchingNow => 'Mirando ahora';

  @override
  String get pinLimitReached => 'Has alcanzado el límite de 5 títulos fijados.';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get notificationTitle => '¡Ya disponible!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title ya está disponible en $provider.';
  }

  @override
  String get notificationNewSeasonTitle => '¡Nueva temporada!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nueva temporada de $title disponible en $provider.';
  }

  @override
  String get selectRegion => 'Selecciona la región';

  @override
  String get searchRegion => 'Buscar una región';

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
  String get notifications => 'Notificaciones';

  @override
  String get notificationsPermissionRequired =>
      'Debes permitir las notificaciones en los ajustes del sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Para recibir avisos de disponibilidad de películas y nuevas temporadas, debes activar las notificaciones en los ajustes del sistema.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get settings => 'Configuración';

  @override
  String get errorMessageGeneric =>
      'Ha ocurrido un error. Inténtalo de nuevo más tarde.';

  @override
  String get notificationsHistory => 'Últimas notificaciones';

  @override
  String get notifyCompleteSeason => 'Notificar temporada completa';

  @override
  String get episodes => 'Episodios';

  @override
  String get selectSeason => 'Ver las temporadas';

  @override
  String seasonLabel(Object count) {
    return 'Temporada $count';
  }

  @override
  String get notifyTitle => 'Notificar nuevas temporadas';

  @override
  String get notifyMessage =>
      '¿Quieres recibir una notificación cuando se emita una nueva temporada?';

  @override
  String get no => 'No';

  @override
  String get none => 'Ninguno';

  @override
  String get results => 'Resultados';

  @override
  String inRoleContext(Object context) {
    return ' en $context';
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
  String get translations => 'Traducciones';

  @override
  String get copiedToClipboard => 'Texto copiado al portapapeles';

  @override
  String get close => 'Cerrar';

  @override
  String get autoTranslation => 'Traducción Automática';

  @override
  String get originalText => 'Texto Original';

  @override
  String get addToHomeScreen => 'Añadir a la pantalla de inicio';

  @override
  String get shortcutFailed => 'No se ha podido añadir el acceso directo';

  @override
  String get rate => 'Valora';

  @override
  String get watchOn => 'Más información';

  @override
  String get status => 'Estado';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Inteligencia Artificial';

  @override
  String get aiSettingsSubtitle => 'Búsqueda inteligente y funciones de IA';

  @override
  String get aiProviderLabel => 'Proveedor de IA';

  @override
  String get aiGoogleSettingsDescription =>
      'Las funciones de IA te permiten encontrar películas y series basándose en descripciones en lenguaje natural y más herramientas inteligentes. Para utilizarlas sin coste, puedes obtener una clave gratuita en Google AI Studio (sin necesidad de tarjeta).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obtener clave en Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Clave API de Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ej. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      '¿Seguro que quieres eliminar la clave API de Google AI Studio de este dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'Las funciones de IA te permiten encontrar películas y series basándose en descripciones en lenguaje natural y más herramientas inteligentes. Para utilizarlas, puedes obtener una clave gratuita en OpenRouter (sin necesidad de tarjeta).';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obtener clave en OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Clave API de OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Guardar clave';

  @override
  String get aiDeleteKeyButton => 'Eliminar';

  @override
  String get aiKeySaved => 'Clave API guardada correctamente';

  @override
  String get aiKeyCleared => 'Clave API eliminada';

  @override
  String get aiStatusNotConfigured => 'Clave API no configurada';

  @override
  String get aiModelLabel => 'Modelo de IA';

  @override
  String get aiModelHelper =>
      'Selecciona el modelo que se utilizará para búsquedas y traducciones. Los modelos gratuitos no consumen créditos.';

  @override
  String get aiThinkingLabel => 'Nivel de pensamiento';

  @override
  String get aiThinkingHelper =>
      'Controla la profundidad de razonamiento del modelo. Un nivel más alto mejora la calidad pero puede tardar más.';

  @override
  String get aiThinkingLow => 'Bajo';

  @override
  String get aiThinkingMedium => 'Medio';

  @override
  String get aiThinkingHigh => 'Alto';

  @override
  String get aiOpenRouterModelFreeLabel => 'Gratuito (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automático (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Modelo personalizado...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'ej. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Eliminar';

  @override
  String get aiDeleteConfirmTitle => 'Eliminar clave API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      '¿Seguro que quieres eliminar la clave API? Ten en cuenta que OpenRouter no permite consultar la clave una vez creada y tendrás que generar una nueva si no la tienes guardada.';

  @override
  String get searchTimeout =>
      'La búsqueda ha tardado demasiado tiempo en responder. Inténtalo de nuevo.';

  @override
  String get aiSearchTimeout =>
      'La búsqueda con IA ha tardado demasiado tiempo. Prueba con una descripción menos específica o más corta.';

  @override
  String get aiSearchError =>
      'Se ha producido un error en la búsqueda IA. Inténtalo de nuevo.';

  @override
  String get aiTranslationTimeout =>
      'La traducción con IA ha tardado demasiado en responder. Inténtalo de nuevo más tarde o cambia de modelo.';

  @override
  String get aiTranslationError =>
      'Se ha producido un error en la traducción con IA. Inténtalo de nuevo.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Se ha superado el límite temporal de la API. Espera $seconds segundos antes de volver a intentarlo.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Se ha superado el límite temporal de la API. Espera un momento antes de volver a intentarlo.';

  @override
  String get signInWithGoogle => 'Inicia sesión con Google';

  @override
  String get loginSubtitle =>
      'Inicia sesión para guardar y sincronizar tus listas y valoraciones.';

  @override
  String get googleSignInButton => 'Continuar con Google';

  @override
  String get tmdbAccount => 'Cuenta de TMDb';

  @override
  String get tmdbImport => 'Importación de TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importación de TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importa tus datos de TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Puedes importar tus listas de seguimiento y valoraciones desde tu cuenta de TMDb a tu cuenta de MovieScout. Deberás iniciar sesión en TMDb. Una vez finalizada la importación, la sesión de TMDb se cerrará automáticamente.';

  @override
  String get tmdbImportStartButton => 'Comenzar la importación';

  @override
  String get tmdbImportSuccess => '¡Datos importados con éxito!';

  @override
  String get tmdbImportDownloadingWatchlist =>
      'Descargando la lista de seguimiento...';

  @override
  String get tmdbImportDownloadingRateslist =>
      'Descargando las valoraciones...';

  @override
  String get tmdbImportDownloadingEpisodes =>
      'Descargando episodios valorados...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count títulos en la lista de seguimiento';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count títulos valorados';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episodios valorados';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronización con la cuenta';

  @override
  String get tmdbImportUploading => 'Subiendo a tu cuenta...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count elementos subidos a tu cuenta';
  }

  @override
  String get tmdbImportError => 'Error al importar los datos';

  @override
  String get tmdbImportConsentText =>
      'La importación añadirá tus listas y valoraciones de TMDb a tu cuenta de MovieScout de forma segura.';

  @override
  String get loginConsentText =>
      'Al iniciar sesión, aceptas almacenar tus datos en los servidores de MovieScout para sincronizarlos entre dispositivos, de acuerdo con nuestra ';

  @override
  String get termsOfService => 'términos de servicio';

  @override
  String get andThe => ' y los ';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmMessage =>
      '¿Seguro que quieres eliminar tu cuenta? Esta acción es irreversible y eliminará todas tus listas y datos de forma permanente.';

  @override
  String get deleteAccountSuccess => 'Tu cuenta se ha eliminado correctamente';

  @override
  String get deleteAccountError => 'Error al eliminar la cuenta';

  @override
  String get comments => 'Comentarios';

  @override
  String get addComment => 'Añadir comentario';

  @override
  String get editComment => 'Editar comentario';

  @override
  String get deleteComment => 'Eliminar comentario';

  @override
  String get writeComment => 'Escribe un comentario...';

  @override
  String get noCommentsYet => 'Aún no hay comentarios';

  @override
  String get signInToComment => 'Inicia sesión para añadir un comentario';

  @override
  String get deleteCommentConfirm =>
      '¿Seguro que quieres eliminar tu comentario?';

  @override
  String get save => 'Guardar';

  @override
  String get you => 'Tú';

  @override
  String get followingTab => 'Siguiendo';

  @override
  String get users => 'Usuarios';

  @override
  String get user => 'Usuario';

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'Siguiendo';

  @override
  String get unfollow => 'Dejar de seguir';

  @override
  String get latestRatedTitles => 'Últimos títulos valorados';

  @override
  String get emptyFollowingList => 'Aún no sigues a ningún usuario.';

  @override
  String get emptyFollowingSearchHint =>
      'Busca usuarios para seguirlos y ver su actividad.';

  @override
  String get searchUsers => 'Buscar usuarios';

  @override
  String get searchUsersPlaceholder => 'Buscar un usuario...';

  @override
  String get noUsersFound => 'No se ha encontrado ningún usuario';

  @override
  String get networkErrorMessage =>
      'No se ha podido conectar con el servidor. Comprueba la conexión a internet.';

  @override
  String get publicProfileTitle => 'Perfil público';

  @override
  String get publicProfileSubtitle =>
      'Activa tu perfil público para compartir lo que ves con la comunidad';

  @override
  String get privateProfileMessage => 'Este perfil es privado';

  @override
  String get enablePublicProfileBanner =>
      'Activa tu perfil público para compartir lo que ves con la comunidad. Se puede desactivar desde la configuración.';

  @override
  String get enablePublicProfileButton => 'Activar perfil público';

  @override
  String get noWatchingNowTitles => 'No está viendo ningún título ahora mismo';

  @override
  String get noRatedTitles => 'No hay ningún título valorado';

  @override
  String get communityTabTitle => 'Pestaña de comunidad';

  @override
  String get communityTabSubtitle =>
      'Muestra la pestaña de comunidad en la barra de navegación';

  @override
  String get emptyFollowingCommunityHint =>
      'Puedes ocultar esta pestaña desde la configuración si no la usas.';

  @override
  String get shareAppCommunityPrompt =>
      'Comparte MovieScout con tus conocidos y empieza a crear tu comunidad.';

  @override
  String get shareAppButton => 'Compartir MovieScout';

  @override
  String get shareAppMessage =>
      '¡Únete a MovieScout para descubrir y compartir películas y series!';

  @override
  String get shareAppGooglePlay => 'Instálala en Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferencias de contenido';

  @override
  String get settingsSectionNotifications => 'Notificaciones';

  @override
  String get settingsSectionCommunity => 'Comunidad y perfil';

  @override
  String get settingsSectionTools => 'Herramientas y funciones';

  @override
  String get settingsSectionData => 'Datos e importación';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Avisos de disponibilidad activos';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Avisos de disponibilidad desactivados';

  @override
  String get settingsNotifySeasonComplete =>
      'Avisa cuando la temporada está completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Avisa solo cuando se estrena el primer capítulo';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataformas seleccionadas';
  }

  @override
  String get settingsProvidersNone => 'Ninguna plataforma seleccionada';

  @override
  String get settingsAiConfigured => 'Clave de API configurada';

  @override
  String get settingsAiNotConfigured => 'Sin clave configurada';

  @override
  String get settingsProfilePublic => 'Visible para la comunidad';

  @override
  String get settingsProfilePrivate => 'Perfil privado';

  @override
  String get settingsCommunityVisible => 'Visible en la barra inferior';

  @override
  String get settingsCommunityHidden => 'Oculta';

  @override
  String get settingsEditVisible => 'Visibles en las fichas';

  @override
  String get settingsEditHidden => 'Ocultos';

  @override
  String get settingsImdbSubtitle =>
      'Archivo CSV (lista de seguimiento y valoraciones)';

  @override
  String get settingsTmdbSubtitle => 'Lista de seguimiento y valoraciones';

  @override
  String get settingsDeleteAccountSubtitle => 'Acción irreversible';

  @override
  String get understood => 'Entendido';

  @override
  String get settingsInfoProvidersTitle => 'Plataformas de contenido';

  @override
  String get settingsInfoProvidersIntro =>
      '¿Cómo utiliza MovieScout tus plataformas?';

  @override
  String get settingsInfoProvidersItem1Title => 'Avisos de disponibilidad';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout actualiza periódicamente cada título de tu lista desde TMDb (con datos de JustWatch) para saber dónde se emite. Si coincide con alguna de las plataformas que has marcado aquí, te avisa.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro en búsquedas y listas';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Podrás filtrar rápidamente el catálogo para ver solo el contenido disponible con tus suscripciones activas.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catálogo según tu región';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'La disponibilidad se adapta automáticamente al país seleccionado en la configuración.';

  @override
  String get settingsInfoNotificationsTitle =>
      '¿Cómo funcionan las notificaciones?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Avisos automáticos de disponibilidad';

  @override
  String get settingsInfoNotificationsItem1Title => 'Llegada a tus plataformas';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Te avisaremos cuando un título de tu lista de seguimiento pase a estar disponible en alguna de tus plataformas seleccionadas.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Nuevas temporadas de series';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Por defecto te avisamos con el primer capítulo. Si activas \'Temporada completa\', solo te avisaremos cuando se hayan emitido todos los episodios.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Comprobaciones en segundo plano';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'La app comprueba novedades periódicamente de forma silenciosa y sin gastar batería innecesaria.';

  @override
  String get settingsInfoAiTitle => 'Inteligencia Artificial';

  @override
  String get settingsInfoAiIntro =>
      'Mejoras en la búsqueda y traducción de títulos';

  @override
  String get settingsInfoAiItem1Title => 'Traducciones contextuales';

  @override
  String get settingsInfoAiItem1Desc =>
      'Genera traducciones naturales de sinopsis y títulos adaptadas al tono cinematográfico cuando no están disponibles en tu idioma.';

  @override
  String get settingsInfoAiItem2Title => 'Búsqueda inteligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Encuentra películas describiendo escenas, argumentos o personajes aunque no recuerdes el título.';

  @override
  String get settingsInfoAiItem3Title => 'Clave privada y segura';

  @override
  String get settingsInfoAiItem3Desc =>
      'Tu clave de API se guarda exclusivamente en tu dispositivo de forma segura y privada.';

  @override
  String get settingsInfoAiNote =>
      'Importante: Los modelos gratuitos de IA pueden tener tiempos de respuesta más lentos o límites temporales de peticiones.';

  @override
  String get settingsInfoProfileTitle => 'Perfil Público y Comunidad';

  @override
  String get settingsInfoProfileIntro => 'La dimensión social de MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Comparte tu actividad';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permite que otros usuarios puedan encontrar tu perfil, seguirte y ver qué títulos estás viendo y tus valoraciones.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacidad garantizada';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Puedes desactivar el perfil público cuando quieras. Solo se comparten títulos y valoraciones, nunca datos personales.';

  @override
  String get settingsInfoProfileItem3Title => 'Pestaña de comunidad';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Puedes mostrar u ocultar la pestaña de comunidad en la barra de navegación inferior según tus preferencias.';

  @override
  String get settingsInfoEditTitle => 'Colaboración y edición en TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Ayuda a hacer crecer la base de datos libre y a mejorar la información.';

  @override
  String get settingsInfoEditItem1Title => 'Acceso directo desde la ficha';

  @override
  String get settingsInfoEditItem1Desc =>
      'Muestra un icono de lápiz en las fichas de películas y series para acceder directamente a su página de edición.';

  @override
  String get settingsInfoEditItem2Title => 'Comunidad y datos abiertos';

  @override
  String get settingsInfoEditItem2Desc =>
      'Toda la información de MovieScout proviene de The Movie Database (TMDb), un proyecto colaborativo mantenido por la comunidad.';

  @override
  String get settingsInfoEditItem3Title => 'Mejora de contenido y traducciones';

  @override
  String get settingsInfoEditItem3Desc =>
      'Puedes añadir o corregir títulos, sinopsis y detalles en cualquier idioma para que todo el mundo pueda beneficiarse.';

  @override
  String get settingsInfoEditNote =>
      'Para editar contenido en TMDb solo necesitas iniciar sesión con una cuenta gratuita en themoviedb.org.';

  @override
  String get spanishLatam => 'Español (Latinoamérica)';

  @override
  String get discoveryResetFilters => 'Restablecer filtros';

  @override
  String get discoveryThemeAny => 'Cualquiera';

  @override
  String get discoveryThemeSpace => 'Espacio y Universo';

  @override
  String get discoveryThemeTimeTravel => 'Viajes en el tiempo y Multiverso';

  @override
  String get discoveryThemeDystopiaAi => 'Distopías, IA y Cyberpunk';

  @override
  String get discoveryThemeHeist => 'Atracos y Estafas';

  @override
  String get discoveryThemeWhodunit => 'Intriga y Enigmas (Whodunit)';

  @override
  String get discoveryThemePsychologicalThriller => 'Thrillers psicológicos';

  @override
  String get discoveryThemeSuperhero => 'Superhéroes y Cómics';

  @override
  String get discoveryThemeZombiesApocalypse => 'Zombis y Apocalipsis';

  @override
  String get discoveryThemeSupernatural => 'Fantasmas y Sobrenatural';

  @override
  String get discoveryThemeMedievalFantasy => 'Medieval y Brujería';

  @override
  String get discoveryThemeWar => 'Guerra y Conflictos bélicos';

  @override
  String get discoveryThemeAdrenalineAction => 'Acción y Adrenalina';

  @override
  String get discoveryThemeComedy => 'Comedia para desconectar';

  @override
  String get discoveryThemeTearjerkerDrama => 'Drama y Emoción';

  @override
  String get discoveryThemeSurvivalAdventure => 'Aventura y Supervivencia';

  @override
  String get discoveryThemeFilmNoirMafia => 'Cine Negro y Mafia';

  @override
  String get discoveryModeForYou => 'Para ti';

  @override
  String get discoveryModeHiddenGems => 'Joyas ocultas';

  @override
  String get discoveryModeTopRated => 'Aclamadas';

  @override
  String get discoveryModeNewReleases => 'Estrenos';

  @override
  String get discoveryEpochAll => 'Todas las épocas';

  @override
  String get discoveryEpoch2020s => 'Actuales (2020s)';

  @override
  String get discoveryEpoch2010s => 'Década 2010s';

  @override
  String get discoveryEpoch2000s => 'Década 2000s';

  @override
  String get discoveryEpoch80s90s => 'Años 80s y 90s';

  @override
  String get discoveryEpochClassics => 'Clásicos (< 1980)';

  @override
  String get discoveryDurationAny => 'Cualquier duración';

  @override
  String get discoveryDurationShort => 'Películas cortas (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Estándar (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Épicas (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Cortometrajes (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Solo disponibles en tus plataformas';

  @override
  String get noProvidersSelectedPrompt =>
      'Selecciona tus plataformas para ver solo títulos disponibles ahora.';

  @override
  String get emptyWatchlistTitle => 'Tu lista está vacía';

  @override
  String get emptyWatchlistMessage =>
      'Añade las películas y series que quieras ver para tenerlas siempre a mano.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Inicia sesión para guardar tus títulos pendientes y sincronizarlos en todos tus dispositivos.';

  @override
  String get emptySearchTitle => 'Sin resultados';

  @override
  String get emptySearchMessage =>
      'No hemos encontrado ningún título o persona que coincida. Revisa la ortografía o prueba otra búsqueda.';

  @override
  String get emptyDiscoveryTitle => 'Ningún título encontrado';

  @override
  String get emptyDiscoveryMessage =>
      'No hay títulos que coincidan con todos los filtros. Prueba a cambiar o quitar algún filtro.';

  @override
  String get emptyRatesMessage =>
      'Puntúa las películas y series que hayas visto para recordar qué te parecieron y recibir mejores recomendaciones.';

  @override
  String get emptyFollowingGuestTitle => 'Conecta con la comunidad';

  @override
  String get emptyFollowingGuestMessage =>
      'Inicia sesión para seguir a otros usuarios, descubrir qué ven y compartir valoraciones.';

  @override
  String get existingTranslation => 'Traducción existente';

  @override
  String otherTranslations(Object count) {
    return 'Otras traducciones ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Todavía no hay un prompt optimizado para $language (se usará el de inglés).';
  }

  @override
  String get aiPromptRequestButton => 'Solicitar';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Solicitud de prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Hola,\n\nMe gustaría solicitar un prompt de traducción con IA optimizado para $language ($code).\n\nSi lo necesitáis, también me ofrezco a colaborar en la redacción o revisión del prompt en este idioma.';
  }

  @override
  String get applyTranslationToTmdb => 'Abrir en TMDb y rellenar';

  @override
  String get tmdbEditPageTitle => 'Editar en TMDb';

  @override
  String get tmdbInjectTranslation => 'Rellenar campos';

  @override
  String get tmdbEditLoginRequired =>
      'Inicia sesión en TMDb; los campos se rellenarán automáticamente al cargar la página de edición.';

  @override
  String get tmdbTranslationInjected =>
      'Campos rellenados con la traducción. Revísalos y guarda los cambios en TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'No se han detectado los campos de edición aquí. Abre los campos de traducción y pulsa Rellenar campos.';

  @override
  String get sessionExpiredMessage =>
      'Tu sesión se ha cerrado de forma inesperada. Por favor, inicia sesión de nuevo.';

  @override
  String get tmdbSaveTranslation => 'Guardar en TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'No se ha encontrado el botón de guardar en esta página.';

  @override
  String get emptyNotificationsTitle => 'Sin notificaciones';

  @override
  String get emptyNotificationsMessage =>
      'Aquí verás los avisos cuando algún título de tu lista esté disponible o se estrene una nueva temporada.';

  @override
  String get emptyRegionsFound => 'Ninguna región encontrada';

  @override
  String get emptyTranslationsTitle => 'Sin traducciones';

  @override
  String get emptyTranslationsMessage =>
      'No se ha encontrado ninguna traducción registrada para este título.';

  @override
  String get emptyCreditsTitle => 'Sin créditos';

  @override
  String get emptyCreditsMessage =>
      'No hay ninguna película ni serie registrada para esta persona en este apartado.';

  @override
  String get emptyPeopleFound => 'Ninguna persona encontrada';

  @override
  String get retry => 'Reintentar';

  @override
  String get publicCommentTitle => 'Comentario público';

  @override
  String get privateCommentTitle => 'Comentario privado';

  @override
  String get publicCommentSubtitle => 'Visible para todos';

  @override
  String get privateCommentSubtitle => 'Solo visible para ti';

  @override
  String get publicCommentBadge => 'Público';

  @override
  String get privateCommentBadge => 'Privado';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardChangesMessage =>
      'Tienes cambios sin guardar. Si sales ahora, se perderán.';

  @override
  String get discard => 'Descartar';

  @override
  String get makeCommentPublic => 'Hacer público';

  @override
  String get makeCommentPrivate => 'Hacer privado';

  @override
  String get loginOrDivider => 'o';

  @override
  String get emailAddressLabel => 'Correo electrónico';

  @override
  String get emailAddressHint => 'nombre@ejemplo.com';

  @override
  String get emailInvalidError => 'Introduce un correo electrónico válido.';

  @override
  String get otpSendCodeButton => 'Recibir un código por correo';

  @override
  String get otpCodeLabel => 'Código de verificación';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Hemos enviado un código de 8 dígitos a $email.';
  }

  @override
  String get otpVerifyButton => 'Verificar y entrar';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Cambiar correo';

  @override
  String get otpInvalidCodeError => 'El código no es válido o ha caducado.';

  @override
  String get otpSendFailedError =>
      'No se ha podido enviar el código. Inténtalo de nuevo más tarde.';

  @override
  String get otpRateLimitError =>
      'Has hecho demasiados intentos. Espera un momento antes de volver a intentarlo.';

  @override
  String get editUsernameTitle => 'Nombre de usuario';

  @override
  String get editUsernameHint => 'Cómo te verán otros usuarios';

  @override
  String get usernameInvalidError =>
      'Introduce un nombre de usuario válido (máx. 50 caracteres).';

  @override
  String get usernameUpdatedSuccess => 'Nombre de usuario actualizado';

  @override
  String get usernameNotSet => 'Sin definir';

  @override
  String otpEmailSubject(Object code) {
    return 'Tu código de acceso a MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Código de verificación';

  @override
  String get otpEmailIntro =>
      'Introduce este código de 8 dígitos en MovieScout para iniciar sesión:';

  @override
  String get otpEmailExpiry =>
      'Este código caducará pronto. Si no has solicitado este correo, puedes ignorarlo.';

  @override
  String get otpEmailFooter => 'El equipo de MovieScout';

  @override
  String get otpEmailMadeIn => 'Hecho con ❤️ desde Barcelona';

  @override
  String get avatarChangeButton => 'Cambiar foto';

  @override
  String get avatarRemoveButton => 'Eliminar foto';

  @override
  String get avatarUpdatedSuccess => 'Foto de perfil actualizada';

  @override
  String get avatarRemovedSuccess => 'Foto de perfil eliminada';

  @override
  String get avatarUploadError =>
      'No se ha podido actualizar la foto de perfil.';

  @override
  String get avatarTooLargeError =>
      'La imagen es demasiado grande (máx. 200 KB tras comprimir).';

  @override
  String get avatarInvalidTypeError =>
      'Formato de imagen no compatible. Usa JPG, PNG o WebP.';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');

  @override
  String get notificationDownloadingTitle => 'Descargando Detalles';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Obteniendo datos de títulos ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Actualizando Plataformas';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Verificando disponibilidad ($progress/$total)...';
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
  String get selectLanguage => 'Selecciona el idioma';

  @override
  String get messageEmptyLogin => 'Iniciar sesión en MovieScout';

  @override
  String get searchAiHint => 'Describe la película o serie que buscas...';

  @override
  String get searchBarHint => 'Películas, series, personas...';

  @override
  String get searchAiTooltip => 'Búsqueda Inteligente (IA)';

  @override
  String get searchTitle => 'Búsqueda';

  @override
  String get searchPerson => 'Busca a alguien';

  @override
  String get gallery => 'Galería';

  @override
  String get searchProvider => 'Busca una plataforma';

  @override
  String get trailer => 'Tráiler';

  @override
  String get includeGenres => 'Incluir';

  @override
  String get excludeGenres => 'Excluir';

  @override
  String get pressBackAgainToExit => 'Presiona de nuevo para salir';

  @override
  String get back => 'Atrás';

  @override
  String get username => 'Usuario';

  @override
  String get anonymousUser => 'Sin usuario';

  @override
  String get loginTitle => 'Inicio de sesión';

  @override
  String get login => 'Inicia sesión';

  @override
  String get logout => 'Cierra sesión';

  @override
  String get loginSuccess => 'Sesión iniciada correctamente.';

  @override
  String get loginFailed => 'Usuario o contraseña incorrectos.';

  @override
  String get logoutSuccess => 'Sesión cerrada correctamente.';

  @override
  String get loginToTmdb => 'Inicia sesión en TMDb';

  @override
  String get completeLoginToTmdb => 'Completa el inicio de sesión';

  @override
  String get signInToWatchlist =>
      'Es necesario iniciar sesión para agregar títulos.';

  @override
  String get tvShow => 'Serie';

  @override
  String get movie => 'Película';

  @override
  String get select => 'Selecciona';

  @override
  String get imdbImport => 'Importación de IMDB';

  @override
  String get imdbImportHint => 'Selecciona un archivo CSV exportado de IMDB';

  @override
  String get imdbImportWatchlist => 'Importar Para Ver';

  @override
  String get imdbImportRateslist => 'Importar calificaciones';

  @override
  String get missingDescription => 'Falta la descripción';

  @override
  String get flatrateProviders => 'Suscripción';

  @override
  String get rentProviders => 'Renta';

  @override
  String get buyProviders => 'Compra';

  @override
  String get freeProviders => 'Gratis';

  @override
  String get adsProviders => 'Con anuncios';

  @override
  String get allTypes => 'Títulos';

  @override
  String get movies => 'Películas';

  @override
  String get tvshows => 'Series';

  @override
  String get miniseries => 'Miniseries';

  @override
  String get collection => 'Colección';

  @override
  String get seeCollection => 'Ver la colección';

  @override
  String get sortAlphabetically => 'Alfabético';

  @override
  String get sortRating => 'Calificación';

  @override
  String get sortUserRating => 'Calificación (Mía)';

  @override
  String get sortReleaseDate => 'Fecha de estreno';

  @override
  String get sortRuntime => 'Duración';

  @override
  String get sortDateRated => 'Fecha de calificación';

  @override
  String get sortRelevance => 'Relevancia';

  @override
  String get sortAddedOrder => 'Fecha de adición';

  @override
  String get genres => 'Géneros';

  @override
  String get titles => 'Títulos';

  @override
  String get rate_date => 'Fecha de calificación';

  @override
  String get your_rate => 'Tu calificación';

  @override
  String get reset_rate => 'Elimina tu calificación';

  @override
  String get emptyRates => 'Todavía no has calificado ningún título.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Marcar como visto';

  @override
  String get ratedOnly => 'Calificadas';

  @override
  String get seenOnly => 'Vistas';

  @override
  String get followingOnly => 'Siguiendo';

  @override
  String get watchlistTitle => 'Por ver';

  @override
  String get rateslistTitle => 'Calificadas';

  @override
  String get yes => 'Sí';

  @override
  String get cancel => 'Cancela';

  @override
  String get originaTitle => 'Título original';

  @override
  String get originalLanguage => 'Idioma original';

  @override
  String get originCountry => 'País';

  @override
  String get defaultScheme => 'Por defecto';

  @override
  String get about => 'Sobre...';

  @override
  String get aboutDescription =>
      'MovieScout es tu buscador de películas y series con datos de TMDb, OMDb y JustWatch.';

  @override
  String get aboutGithub => 'Visita el proyecto en ';

  @override
  String get apiDisclaimer =>
      'Este producto utiliza la API de TMDB, pero no está avalado ni certificado por TMDB.';

  @override
  String get privacyDisclaimerPrefix => 'Consulta la ';

  @override
  String get privacyDisclaimer => 'política de privacidad';

  @override
  String get recommended => 'Recomendados';

  @override
  String get providersTitle => 'Plataformas de contenido';

  @override
  String get providers => 'Plataformas';

  @override
  String get filterByProviders => 'Solo disponibles';

  @override
  String get noProvidersAvailable => 'No hay plataformas disponibles';

  @override
  String get discoverlistTitle => 'Descubre';

  @override
  String get notReleasedYet => 'Todavia no se ha estrenado';

  @override
  String get unknownDuration => 'Duración no especificada.';

  @override
  String get cast => 'Elenco';

  @override
  String get crew => 'Equipo técnico';

  @override
  String get seeThemAll => 'Ver todo';

  @override
  String get ratedCredits => 'Créditos calificados';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get deathDate => 'Fecha de defunción';

  @override
  String get placeOfBirth => 'Lugar de nacimiento';

  @override
  String get years => 'Años';

  @override
  String get job => 'Cargo';

  @override
  String get department => 'Departamento';

  @override
  String get watchingNow => 'Viendo ahora';

  @override
  String get pinLimitReached => 'Has alcanzado el límite de 5 títulos fijados.';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get notificationTitle => '¡Ya disponible!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title ya está disponible en $provider.';
  }

  @override
  String get notificationNewSeasonTitle => '¡Nueva temporada!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nueva temporada de $title disponible en $provider.';
  }

  @override
  String get selectRegion => 'Selecciona la región';

  @override
  String get searchRegion => 'Buscar una región';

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
  String get notifications => 'Notificaciones';

  @override
  String get notificationsPermissionRequired =>
      'Debes permitir las notificaciones en la configuración del sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Para recibir avisos de disponibilidad de películas y nuevas temporadas, debes activar las notificaciones en la configuración del sistema.';

  @override
  String get openSettings => 'Abrir configuración';

  @override
  String get settings => 'Configuración';

  @override
  String get errorMessageGeneric =>
      'Ha ocurrido un error. Inténtalo de nuevo más tarde.';

  @override
  String get notificationsHistory => 'Últimas notificaciones';

  @override
  String get notifyCompleteSeason => 'Notificar temporada completa';

  @override
  String get episodes => 'Episodios';

  @override
  String get selectSeason => 'Ver las temporadas';

  @override
  String seasonLabel(Object count) {
    return 'Temporada $count';
  }

  @override
  String get notifyTitle => 'Notificar nuevas temporadas';

  @override
  String get notifyMessage =>
      '¿Quieres recibir una notificación cuando se estrene una nueva temporada?';

  @override
  String get no => 'No';

  @override
  String get none => 'Ninguno';

  @override
  String get results => 'Resultados';

  @override
  String inRoleContext(Object context) {
    return ' en $context';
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
  String get translations => 'Traducciones';

  @override
  String get copiedToClipboard => 'Texto copiado al portapapeles';

  @override
  String get close => 'Cerrar';

  @override
  String get autoTranslation => 'Traducción Automática';

  @override
  String get originalText => 'Texto Original';

  @override
  String get addToHomeScreen => 'Agregar a la pantalla de inicio';

  @override
  String get shortcutFailed => 'No se pudo agregar el acceso directo';

  @override
  String get rate => 'Califica';

  @override
  String get watchOn => 'Más información';

  @override
  String get status => 'Estado';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Inteligencia Artificial';

  @override
  String get aiSettingsSubtitle => 'Búsqueda inteligente y funciones de IA';

  @override
  String get aiProviderLabel => 'Proveedor de IA';

  @override
  String get aiGoogleSettingsDescription =>
      'Las funciones de IA te permiten encontrar películas y series basándose en descripciones en lenguaje natural y más herramientas inteligentes. Para utilizarlas sin costo, puedes obtener una clave gratuita en Google AI Studio (sin necesidad de tarjeta).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obtener clave en Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Clave API de Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ej. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      '¿Seguro que deseas eliminar la clave de API de Google AI Studio de este dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'Las funciones de IA te permiten encontrar películas y series basándose en descripciones en lenguaje natural y más herramientas inteligentes. Para utilizarlas, puedes obtener una clave gratuita en OpenRouter (sin necesidad de tarjeta).';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obtener clave en OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Clave API de OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Guardar clave';

  @override
  String get aiDeleteKeyButton => 'Eliminar';

  @override
  String get aiKeySaved => 'Clave API guardada correctamente';

  @override
  String get aiKeyCleared => 'Clave API eliminada';

  @override
  String get aiStatusNotConfigured => 'Clave API no configurada';

  @override
  String get aiModelLabel => 'Modelo de IA';

  @override
  String get aiModelHelper =>
      'Selecciona el modelo que se utilizará para búsquedas y traducciones. Los modelos gratuitos no consumen créditos.';

  @override
  String get aiThinkingLabel => 'Nivel de pensamiento';

  @override
  String get aiThinkingHelper =>
      'Controla la profundidad de razonamiento del modelo. Un nivel más alto mejora la calidad pero puede tardar más.';

  @override
  String get aiThinkingLow => 'Bajo';

  @override
  String get aiThinkingMedium => 'Medio';

  @override
  String get aiThinkingHigh => 'Alto';

  @override
  String get aiOpenRouterModelFreeLabel => 'Gratuito (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automático (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Modelo personalizado...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'ej. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Eliminar';

  @override
  String get aiDeleteConfirmTitle => 'Eliminar clave API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      '¿Seguro que deseas eliminar la clave de API? Ten en cuenta que OpenRouter no permite consultar la clave una vez creada y tendrás que generar una nueva si no la tienes guardada.';

  @override
  String get searchTimeout =>
      'La búsqueda ha tardado demasiado tiempo en responder. Inténtalo de nuevo.';

  @override
  String get aiSearchTimeout =>
      'La búsqueda con IA ha tardado demasiado tiempo. Prueba con una descripción menos específica o más corta.';

  @override
  String get aiSearchError =>
      'Se ha producido un error en la búsqueda IA. Inténtalo de nuevo.';

  @override
  String get aiTranslationTimeout =>
      'La traducción con IA ha tardado demasiado en responder. Inténtalo de nuevo más tarde o cambia de modelo.';

  @override
  String get aiTranslationError =>
      'Se ha producido un error en la traducción con IA. Inténtalo de nuevo.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Se superó el límite temporal de la API. Espera $seconds segundos antes de volver a intentarlo.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Se superó el límite temporal de la API. Espera un momento antes de volver a intentarlo.';

  @override
  String get signInWithGoogle => 'Inicia sesión con Google';

  @override
  String get loginSubtitle =>
      'Inicia sesión para guardar y sincronizar tus listas y calificaciones.';

  @override
  String get googleSignInButton => 'Continuar con Google';

  @override
  String get tmdbAccount => 'Cuenta de TMDb';

  @override
  String get tmdbImport => 'Importación de TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importación de TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importa tus datos de TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Puedes importar tus listas de seguimiento y calificaciones desde tu cuenta de TMDb a tu cuenta de MovieScout. Deberás iniciar sesión en TMDb. Una vez finalizada la importación, la sesión de TMDb se cerrará automáticamente.';

  @override
  String get tmdbImportStartButton => 'Comenzar la importación';

  @override
  String get tmdbImportSuccess => '¡Datos importados con éxito!';

  @override
  String get tmdbImportDownloadingWatchlist =>
      'Descargando la lista de seguimiento...';

  @override
  String get tmdbImportDownloadingRateslist =>
      'Descargando las calificaciones...';

  @override
  String get tmdbImportDownloadingEpisodes =>
      'Descargando episodios calificados...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count títulos en la lista de seguimiento';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count títulos calificados';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episodios calificados';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronización con la cuenta';

  @override
  String get tmdbImportUploading => 'Subiendo a tu cuenta...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count elementos subidos a tu cuenta';
  }

  @override
  String get tmdbImportError => 'Error al importar los datos';

  @override
  String get tmdbImportConsentText =>
      'La importación agregará tus listas y calificaciones de TMDb a tu cuenta de MovieScout de forma segura.';

  @override
  String get loginConsentText =>
      'Al iniciar sesión, aceptas almacenar tus datos en los servidores de MovieScout para sincronizarlos entre dispositivos, de acuerdo con nuestra ';

  @override
  String get termsOfService => 'términos de servicio';

  @override
  String get andThe => ' y los ';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmMessage =>
      '¿Seguro que deseas eliminar tu cuenta? Esta acción es irreversible y eliminará todas tus listas y datos de forma permanente.';

  @override
  String get deleteAccountSuccess => 'Tu cuenta se ha eliminado correctamente';

  @override
  String get deleteAccountError => 'Error al eliminar la cuenta';

  @override
  String get comments => 'Comentarios';

  @override
  String get addComment => 'Agregar comentario';

  @override
  String get editComment => 'Editar comentario';

  @override
  String get deleteComment => 'Eliminar comentario';

  @override
  String get writeComment => 'Escribe un comentario...';

  @override
  String get noCommentsYet => 'Aún no hay comentarios';

  @override
  String get signInToComment => 'Inicia sesión para agregar un comentario';

  @override
  String get deleteCommentConfirm =>
      '¿Seguro que deseas eliminar tu comentario?';

  @override
  String get save => 'Guardar';

  @override
  String get you => 'Tú';

  @override
  String get followingTab => 'Siguiendo';

  @override
  String get users => 'Usuarios';

  @override
  String get user => 'Usuario';

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'Siguiendo';

  @override
  String get unfollow => 'Dejar de seguir';

  @override
  String get latestRatedTitles => 'Últimos títulos calificados';

  @override
  String get emptyFollowingList => 'Aún no sigues a ningún usuario.';

  @override
  String get emptyFollowingSearchHint =>
      'Busca usuarios para seguirlos y ver su actividad.';

  @override
  String get searchUsers => 'Buscar usuarios';

  @override
  String get searchUsersPlaceholder => 'Buscar un usuario...';

  @override
  String get noUsersFound => 'No se ha encontrado ningún usuario';

  @override
  String get networkErrorMessage =>
      'No se pudo conectar con el servidor. Verifica la conexión a internet.';

  @override
  String get publicProfileTitle => 'Perfil público';

  @override
  String get publicProfileSubtitle =>
      'Activa tu perfil público para compartir lo que ves con la comunidad';

  @override
  String get privateProfileMessage => 'Este perfil es privado';

  @override
  String get enablePublicProfileBanner =>
      'Activa tu perfil público para compartir lo que ves con la comunidad. Se puede desactivar desde la configuración.';

  @override
  String get enablePublicProfileButton => 'Activar perfil público';

  @override
  String get noWatchingNowTitles => 'No está viendo ningún título ahora mismo';

  @override
  String get noRatedTitles => 'No hay ningún título calificado';

  @override
  String get communityTabTitle => 'Pestaña de comunidad';

  @override
  String get communityTabSubtitle =>
      'Muestra la pestaña de comunidad en la barra de navegación';

  @override
  String get emptyFollowingCommunityHint =>
      'Puedes ocultar esta pestaña desde la configuración si no la usas.';

  @override
  String get shareAppCommunityPrompt =>
      'Comparte MovieScout con tus conocidos y empieza a crear tu comunidad.';

  @override
  String get shareAppButton => 'Compartir MovieScout';

  @override
  String get shareAppMessage =>
      '¡Únete a MovieScout para descubrir y compartir películas y series!';

  @override
  String get shareAppGooglePlay => 'Instálala en Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferencias de contenido';

  @override
  String get settingsSectionNotifications => 'Notificaciones';

  @override
  String get settingsSectionCommunity => 'Comunidad y perfil';

  @override
  String get settingsSectionTools => 'Herramientas y funciones';

  @override
  String get settingsSectionData => 'Datos e importación';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Avisos de disponibilidad activos';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Avisos de disponibilidad desactivados';

  @override
  String get settingsNotifySeasonComplete =>
      'Avisa cuando la temporada está completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Avisa solo cuando se estrena el primer capítulo';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataformas seleccionadas';
  }

  @override
  String get settingsProvidersNone => 'Ninguna plataforma seleccionada';

  @override
  String get settingsAiConfigured => 'Clave de API configurada';

  @override
  String get settingsAiNotConfigured => 'Sin clave configurada';

  @override
  String get settingsProfilePublic => 'Visible para la comunidad';

  @override
  String get settingsProfilePrivate => 'Perfil privado';

  @override
  String get settingsCommunityVisible => 'Visible en la barra inferior';

  @override
  String get settingsCommunityHidden => 'Oculta';

  @override
  String get settingsEditVisible => 'Visibles en las fichas';

  @override
  String get settingsEditHidden => 'Ocultos';

  @override
  String get settingsImdbSubtitle =>
      'Archivo CSV (lista de seguimiento y calificaciones)';

  @override
  String get settingsTmdbSubtitle => 'Lista de seguimiento y calificaciones';

  @override
  String get settingsDeleteAccountSubtitle => 'Acción irreversible';

  @override
  String get understood => 'Entendido';

  @override
  String get settingsInfoProvidersTitle => 'Plataformas de contenido';

  @override
  String get settingsInfoProvidersIntro =>
      '¿Cómo utiliza MovieScout tus plataformas?';

  @override
  String get settingsInfoProvidersItem1Title => 'Avisos de disponibilidad';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout actualiza periódicamente cada título de tu lista desde TMDb (con datos de JustWatch) para saber dónde se emite. Si coincide con alguna de las plataformas que has marcado aquí, te avisa.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro en búsquedas y listas';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Podrás filtrar rápidamente el catálogo para ver solo el contenido disponible con tus suscripciones activas.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catálogo según tu región';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'La disponibilidad se adapta automáticamente al país seleccionado en la configuración.';

  @override
  String get settingsInfoNotificationsTitle =>
      '¿Cómo funcionan las notificaciones?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Avisos automáticos de disponibilidad';

  @override
  String get settingsInfoNotificationsItem1Title => 'Llegada a tus plataformas';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Te avisaremos cuando un título de tu lista de seguimiento pase a estar disponible en alguna de tus plataformas seleccionadas.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Nuevas temporadas de series';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Por defecto te avisamos con el primer capítulo. Si activas \'Temporada completa\', solo te avisaremos cuando se hayan emitido todos los episodios.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Verificaciones en segundo plano';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'La app verifica novedades periódicamente de forma silenciosa y sin gastar batería innecesaria.';

  @override
  String get settingsInfoAiTitle => 'Inteligencia Artificial';

  @override
  String get settingsInfoAiIntro =>
      'Mejoras en la búsqueda y traducción de títulos';

  @override
  String get settingsInfoAiItem1Title => 'Traducciones contextuales';

  @override
  String get settingsInfoAiItem1Desc =>
      'Genera traducciones naturales de sinopsis y títulos adaptadas al tono cinematográfico cuando no están disponibles en tu idioma.';

  @override
  String get settingsInfoAiItem2Title => 'Búsqueda inteligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Encuentra películas describiendo escenas, argumentos o personajes aunque no recuerdes el título.';

  @override
  String get settingsInfoAiItem3Title => 'Clave privada y segura';

  @override
  String get settingsInfoAiItem3Desc =>
      'Tu clave de API se guarda exclusivamente en tu dispositivo de forma segura y privada.';

  @override
  String get settingsInfoAiNote =>
      'Importante: Los modelos gratuitos de IA pueden tener tiempos de respuesta más lentos o límites temporales de peticiones.';

  @override
  String get settingsInfoProfileTitle => 'Perfil Público y Comunidad';

  @override
  String get settingsInfoProfileIntro => 'La dimensión social de MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Comparte tu actividad';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permite que otros usuarios puedan encontrar tu perfil, seguirte y ver qué títulos estás viendo y tus calificaciones.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacidad garantizada';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Puedes desactivar el perfil público cuando quieras. Solo se comparten títulos y calificaciones, nunca datos personales.';

  @override
  String get settingsInfoProfileItem3Title => 'Pestaña de comunidad';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Puedes mostrar u ocultar la pestaña de comunidad en la barra de navegación inferior según tus preferencias.';

  @override
  String get settingsInfoEditTitle => 'Colaboración y edición en TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Ayuda a hacer crecer la base de datos libre y a mejorar la información.';

  @override
  String get settingsInfoEditItem1Title => 'Acceso directo desde la ficha';

  @override
  String get settingsInfoEditItem1Desc =>
      'Muestra un icono de lápiz en las fichas de películas y series para acceder directamente a su página de edición.';

  @override
  String get settingsInfoEditItem2Title => 'Comunidad y datos abiertos';

  @override
  String get settingsInfoEditItem2Desc =>
      'Toda la información de MovieScout proviene de The Movie Database (TMDb), un proyecto colaborativo mantenido por la comunidad.';

  @override
  String get settingsInfoEditItem3Title => 'Mejora de contenido y traducciones';

  @override
  String get settingsInfoEditItem3Desc =>
      'Puedes agregar o corregir títulos, sinopsis y detalles en cualquier idioma para que todo el mundo pueda beneficiarse.';

  @override
  String get settingsInfoEditNote =>
      'Para editar contenido en TMDb solo necesitas iniciar sesión con una cuenta gratuita en themoviedb.org.';

  @override
  String get spanishLatam => 'Español (Latinoamérica)';

  @override
  String get discoveryResetFilters => 'Restablecer filtros';

  @override
  String get discoveryThemeAny => 'Cualquiera';

  @override
  String get discoveryThemeSpace => 'Espacio y Universo';

  @override
  String get discoveryThemeTimeTravel => 'Viajes en el tiempo y Multiverso';

  @override
  String get discoveryThemeDystopiaAi => 'Distopías, IA y Cyberpunk';

  @override
  String get discoveryThemeHeist => 'Atracos y Estafas';

  @override
  String get discoveryThemeWhodunit => 'Intriga y Enigmas (Whodunit)';

  @override
  String get discoveryThemePsychologicalThriller => 'Thrillers psicológicos';

  @override
  String get discoveryThemeSuperhero => 'Superhéroes y Cómics';

  @override
  String get discoveryThemeZombiesApocalypse => 'Zombis y Apocalipsis';

  @override
  String get discoveryThemeSupernatural => 'Fantasmas y Sobrenatural';

  @override
  String get discoveryThemeMedievalFantasy => 'Medieval y Brujería';

  @override
  String get discoveryThemeWar => 'Guerra y Conflictos bélicos';

  @override
  String get discoveryThemeAdrenalineAction => 'Acción y Adrenalina';

  @override
  String get discoveryThemeComedy => 'Comedia para desconectar';

  @override
  String get discoveryThemeTearjerkerDrama => 'Drama y Emoción';

  @override
  String get discoveryThemeSurvivalAdventure => 'Aventura y Supervivencia';

  @override
  String get discoveryThemeFilmNoirMafia => 'Cine Negro y Mafia';

  @override
  String get discoveryModeForYou => 'Para ti';

  @override
  String get discoveryModeHiddenGems => 'Joyas ocultas';

  @override
  String get discoveryModeTopRated => 'Aclamadas';

  @override
  String get discoveryModeNewReleases => 'Estrenos';

  @override
  String get discoveryEpochAll => 'Todas las épocas';

  @override
  String get discoveryEpoch2020s => 'Actuales (2020s)';

  @override
  String get discoveryEpoch2010s => 'Década 2010s';

  @override
  String get discoveryEpoch2000s => 'Década 2000s';

  @override
  String get discoveryEpoch80s90s => 'Años 80s y 90s';

  @override
  String get discoveryEpochClassics => 'Clásicos (< 1980)';

  @override
  String get discoveryDurationAny => 'Cualquier duración';

  @override
  String get discoveryDurationShort => 'Películas cortas (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Estándar (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Épicas (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Cortometrajes (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Solo disponibles en tus plataformas';

  @override
  String get noProvidersSelectedPrompt =>
      'Selecciona tus plataformas para ver solo títulos disponibles ahora.';

  @override
  String get emptyWatchlistTitle => 'Tu lista está vacía';

  @override
  String get emptyWatchlistMessage =>
      'Agrega las películas y series que quieras ver para tenerlas siempre a mano.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Inicia sesión para guardar tus títulos pendientes y sincronizarlos en todos tus dispositivos.';

  @override
  String get emptySearchTitle => 'Sin resultados';

  @override
  String get emptySearchMessage =>
      'No encontramos ningún título o persona que coincida. Revisa la ortografía o prueba otra búsqueda.';

  @override
  String get emptyDiscoveryTitle => 'Ningún título encontrado';

  @override
  String get emptyDiscoveryMessage =>
      'No hay títulos que coincidan con todos los filtros. Prueba a cambiar o quitar algún filtro.';

  @override
  String get emptyRatesMessage =>
      'Califica las películas y series que hayas visto para recordar qué te parecieron y recibir mejores recomendaciones.';

  @override
  String get emptyFollowingGuestTitle => 'Conecta con la comunidad';

  @override
  String get emptyFollowingGuestMessage =>
      'Inicia sesión para seguir a otros usuarios, descubrir qué ven y compartir calificaciones.';

  @override
  String get existingTranslation => 'Traducción existente';

  @override
  String otherTranslations(Object count) {
    return 'Otras traducciones ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Todavía no hay un prompt optimizado para $language (se usará el de inglés).';
  }

  @override
  String get aiPromptRequestButton => 'Solicitar';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Solicitud de prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Hola,\n\nMe gustaría solicitar un prompt de traducción con IA optimizado para $language ($code).\n\nSi lo necesitan, también me ofrezco a colaborar en la redacción o revisión del prompt en este idioma.';
  }

  @override
  String get applyTranslationToTmdb => 'Abrir en TMDb y rellenar';

  @override
  String get tmdbEditPageTitle => 'Editar en TMDb';

  @override
  String get tmdbInjectTranslation => 'Rellenar campos';

  @override
  String get tmdbEditLoginRequired =>
      'Inicia sesión en TMDb; los campos se rellenarán automáticamente al cargar la página de edición.';

  @override
  String get tmdbTranslationInjected =>
      'Campos rellenados con la traducción. Revísalos y guarda los cambios en TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'No se han detectado los campos de edición aquí. Abre los campos de traducción y pulsa Rellenar campos.';

  @override
  String get sessionExpiredMessage =>
      'Tu sesión se ha cerrado de forma inesperada. Por favor, inicia sesión de nuevo.';

  @override
  String get tmdbSaveTranslation => 'Guardar en TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'No se encontró el botón de guardar en esta página.';

  @override
  String get emptyNotificationsTitle => 'Sin notificaciones';

  @override
  String get emptyNotificationsMessage =>
      'Aquí verás los avisos cuando algún título de tu lista esté disponible o se estrene una nueva temporada.';

  @override
  String get emptyRegionsFound => 'Ninguna región encontrada';

  @override
  String get emptyTranslationsTitle => 'Sin traducciones';

  @override
  String get emptyTranslationsMessage =>
      'No se encontró ninguna traducción registrada para este título.';

  @override
  String get emptyCreditsTitle => 'Sin créditos';

  @override
  String get emptyCreditsMessage =>
      'No hay ninguna película ni serie registrada para esta persona en esta sección.';

  @override
  String get emptyPeopleFound => 'Ninguna persona encontrada';

  @override
  String get retry => 'Reintentar';

  @override
  String get publicCommentTitle => 'Comentario público';

  @override
  String get privateCommentTitle => 'Comentario privado';

  @override
  String get publicCommentSubtitle => 'Visible para todos';

  @override
  String get privateCommentSubtitle => 'Solo visible para ti';

  @override
  String get publicCommentBadge => 'Público';

  @override
  String get privateCommentBadge => 'Privado';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardChangesMessage =>
      'Tienes cambios sin guardar. Si sales ahora, se perderán.';

  @override
  String get discard => 'Descartar';

  @override
  String get makeCommentPublic => 'Hacer público';

  @override
  String get makeCommentPrivate => 'Hacer privado';

  @override
  String get loginOrDivider => 'o';

  @override
  String get emailAddressLabel => 'Correo electrónico';

  @override
  String get emailAddressHint => 'nombre@ejemplo.com';

  @override
  String get emailInvalidError => 'Ingresa un correo electrónico válido.';

  @override
  String get otpSendCodeButton => 'Recibir un código por correo';

  @override
  String get otpCodeLabel => 'Código de verificación';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Enviamos un código de 8 dígitos a $email.';
  }

  @override
  String get otpVerifyButton => 'Verificar e iniciar sesión';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Cambiar correo';

  @override
  String get otpInvalidCodeError => 'El código no es válido o venció.';

  @override
  String get otpSendFailedError =>
      'No se pudo enviar el código. Intenta de nuevo más tarde.';

  @override
  String get otpRateLimitError =>
      'Demasiados intentos. Espera un momento antes de volver a intentar.';

  @override
  String get editUsernameTitle => 'Nombre de usuario';

  @override
  String get editUsernameHint => 'Cómo te verán otros usuarios';

  @override
  String get usernameInvalidError =>
      'Ingresa un nombre de usuario válido (máx. 50 caracteres).';

  @override
  String get usernameUpdatedSuccess => 'Nombre de usuario actualizado';

  @override
  String get usernameNotSet => 'Sin definir';

  @override
  String otpEmailSubject(Object code) {
    return 'Tu código de acceso a MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Código de verificación';

  @override
  String get otpEmailIntro =>
      'Ingresa este código de 8 dígitos en MovieScout para iniciar sesión:';

  @override
  String get otpEmailExpiry =>
      'Este código vencerá pronto. Si no solicitaste este correo, puedes ignorarlo.';

  @override
  String get otpEmailFooter => 'El equipo de MovieScout';

  @override
  String get otpEmailMadeIn => 'Hecho con ❤️ desde Barcelona';

  @override
  String get avatarChangeButton => 'Cambiar foto';

  @override
  String get avatarRemoveButton => 'Eliminar foto';

  @override
  String get avatarUpdatedSuccess => 'Foto de perfil actualizada';

  @override
  String get avatarRemovedSuccess => 'Foto de perfil eliminada';

  @override
  String get avatarUploadError => 'No se pudo actualizar la foto de perfil.';

  @override
  String get avatarTooLargeError =>
      'La imagen es demasiado grande (máx. 200 KB tras comprimir).';

  @override
  String get avatarInvalidTypeError =>
      'Formato de imagen no compatible. Usa JPG, PNG o WebP.';
}
