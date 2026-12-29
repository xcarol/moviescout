// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get notificationDownloadingTitle =>
      'Téléchargement des détails du titre';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Récupération des données des titres ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Mise à jour des plateformes';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Vérification des disponibilités ($progress/$total)...';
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
  String get selectLanguage => 'Choisir la langue';

  @override
  String get messageEmptyLogin => 'Se connecter à MovieScout';

  @override
  String get searchAiHint =>
      'Décrivez le film ou la série que vous recherchez...';

  @override
  String get searchBarHint => 'Films, séries, personnes...';

  @override
  String get searchAiTooltip => 'Recherche Intelligente (IA)';

  @override
  String get searchTitle => 'Rechercher';

  @override
  String get searchPerson => 'Rechercher une personne';

  @override
  String get gallery => 'Galerie';

  @override
  String get searchProvider => 'Rechercher une plateforme';

  @override
  String get trailer => 'Bande-annonce';

  @override
  String get includeGenres => 'Inclure';

  @override
  String get excludeGenres => 'Exclure';

  @override
  String get pressBackAgainToExit => 'Appuyez à nouveau pour quitter';

  @override
  String get back => 'Retour';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get anonymousUser => 'Utilisateur anonyme';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get login => 'Connexion';

  @override
  String get logout => 'Déconnexion';

  @override
  String get loginSuccess => 'Connecté avec succès.';

  @override
  String get loginFailed => 'Nom d\'utilisateur ou mot de passe incorrect.';

  @override
  String get logoutSuccess => 'Déconnecté avec succès.';

  @override
  String get loginToTmdb => 'Se connecter à TMDb';

  @override
  String get completeLoginToTmdb => 'Terminer le processus de connexion';

  @override
  String get signInToWatchlist =>
      'Vous devez être connecté pour ajouter des titres.';

  @override
  String get tvShow => 'Série';

  @override
  String get movie => 'Film';

  @override
  String get select => 'Sélectionner';

  @override
  String get imdbImport => 'Import IMDb';

  @override
  String get imdbImportHint => 'Sélectionnez un fichier CSV exporté d\'IMDb';

  @override
  String get imdbImportWatchlist => 'Importer la Watchlist';

  @override
  String get imdbImportRateslist => 'Importer les notes';

  @override
  String get missingDescription => 'Description manquante';

  @override
  String get flatrateProviders => 'Abonnement';

  @override
  String get rentProviders => 'Location';

  @override
  String get buyProviders => 'Achat';

  @override
  String get freeProviders => 'Gratuit';

  @override
  String get adsProviders => 'Avec pub';

  @override
  String get allTypes => 'Titres';

  @override
  String get movies => 'Films';

  @override
  String get tvshows => 'Séries';

  @override
  String get miniseries => 'Mini-séries';

  @override
  String get collection => 'Saga';

  @override
  String get seeCollection => 'Voir la saga';

  @override
  String get sortAlphabetically => 'Alphabétique';

  @override
  String get sortRating => 'Note';

  @override
  String get sortUserRating => 'Note (Moi)';

  @override
  String get sortReleaseDate => 'Date de sortie';

  @override
  String get sortRuntime => 'Durée';

  @override
  String get sortDateRated => 'Date d\'évaluation';

  @override
  String get sortRelevance => 'Pertinence';

  @override
  String get sortAddedOrder => 'Date d\'ajout';

  @override
  String get genres => 'Genres';

  @override
  String get titles => 'Titres';

  @override
  String get rate_date => 'Date de notation';

  @override
  String get your_rate => 'Votre note';

  @override
  String get reset_rate => 'Réinitialiser la note';

  @override
  String get emptyRates => 'Vous n\'avez encore noté aucun titre.';

  @override
  String get seen => 'Vu';

  @override
  String get markAsSeen => 'Marquer comme vu';

  @override
  String get ratedOnly => 'Noté';

  @override
  String get seenOnly => 'Vu';

  @override
  String get followingOnly => 'Suivi';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Titres notés';

  @override
  String get yes => 'Oui';

  @override
  String get cancel => 'Annuler';

  @override
  String get originaTitle => 'Titre original';

  @override
  String get originalLanguage => 'Langue originale';

  @override
  String get originCountry => 'Pays';

  @override
  String get defaultScheme => 'Par défaut';

  @override
  String get about => 'À propos...';

  @override
  String get aboutDescription =>
      'MovieScout est votre suivi de films et séries alimenté par TMDb, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Voir le projet sur ';

  @override
  String get apiDisclaimer =>
      'Ce produit utilise l\'API TMDb mais n\'est ni approuvé ni certifié par TMDb.';

  @override
  String get privacyDisclaimerPrefix => 'Consultez la ';

  @override
  String get privacyDisclaimer => 'politique de confidentialité';

  @override
  String get recommended => 'Recommandé';

  @override
  String get providersTitle => 'Plateformes';

  @override
  String get providers => 'Plateformes';

  @override
  String get filterByProviders => 'Disponibles uniquement';

  @override
  String get noProvidersAvailable => 'Aucune plateforme disponible';

  @override
  String get discoverlistTitle => 'Découvrir';

  @override
  String get notReleasedYet => 'Pas encore sorti';

  @override
  String get unknownDuration => 'Durée non spécifiée.';

  @override
  String get cast => 'Distribution';

  @override
  String get crew => 'Équipe technique';

  @override
  String get seeThemAll => 'Voir tout';

  @override
  String get ratedCredits => 'Titres notés';

  @override
  String get birthDate => 'Date de naissance';

  @override
  String get deathDate => 'Date de décès';

  @override
  String get placeOfBirth => 'Lieu de naissance';

  @override
  String get years => 'Années';

  @override
  String get job => 'Poste';

  @override
  String get department => 'Département';

  @override
  String get watchingNow => 'En cours de visionnage';

  @override
  String get pinLimitReached =>
      'Vous avez atteint la limite de 5 titres épinglés.';

  @override
  String get pin => 'Épingler';

  @override
  String get unpin => 'Détacher';

  @override
  String get notificationTitle => 'Maintenant disponible !';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title est maintenant disponible sur $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'Nouvelle saison !';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nouvelle saison de $title disponible sur $provider.';
  }

  @override
  String get selectRegion => 'Choisir la région';

  @override
  String get searchRegion => 'Rechercher une région';

  @override
  String get regionAuto => 'Détection automatique (IP)';

  @override
  String get shareLink => 'Partager';

  @override
  String get director => 'Réalisateur';

  @override
  String get creator => 'Créateur';

  @override
  String get writer => 'Scénariste';

  @override
  String seasonsCount(Object count) {
    return '${count}sais';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsPermissionRequired =>
      'Vous devez autoriser les notifications dans les paramètres système.';

  @override
  String get notificationsPermissionDescription =>
      'Pour être informé de la disponibilité des films et des nouvelles saisons, activez les notifications.';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get settings => 'Paramètres';

  @override
  String get errorMessageGeneric =>
      'Une erreur est survenue. Veuillez réessayer plus tard.';

  @override
  String get notificationsHistory => 'Dernières notifications';

  @override
  String get notifyCompleteSeason => 'Notifier saison complète';

  @override
  String get episodes => 'Épisodes';

  @override
  String get selectSeason => 'Voir les saisons';

  @override
  String seasonLabel(Object count) {
    return 'Saison $count';
  }

  @override
  String get notifyTitle => 'Notifier les nouvelles saisons';

  @override
  String get notifyMessage =>
      'Voulez-vous être notifié lors de la diffusion d\'une nouvelle saison ?';

  @override
  String get no => 'Non';

  @override
  String get none => 'Aucun';

  @override
  String get results => 'Résultats';

  @override
  String inRoleContext(Object context) {
    return ' dans $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Épisode $count';
  }

  @override
  String get edit => 'Modifier';

  @override
  String get showEditContent => 'Afficher le bouton de modification';

  @override
  String get translations => 'Traductions';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get close => 'Fermer';

  @override
  String get autoTranslation => 'Traduction automatique';

  @override
  String get originalText => 'Texte original';

  @override
  String get addToHomeScreen => 'Ajouter à l\'écran d\'accueil';

  @override
  String get shortcutFailed => 'Échec de l\'ajout du raccourci';

  @override
  String get rate => 'Noter';

  @override
  String get watchOn => 'Plus d\'informations';

  @override
  String get status => 'Statut';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Intelligence Artificielle';

  @override
  String get aiSettingsSubtitle => 'Recherche intelligente et fonctions d\'IA';

  @override
  String get aiProviderLabel => 'Fournisseur d\'IA';

  @override
  String get aiGoogleSettingsDescription =>
      'L\'IA vous permet de trouver des films et séries par description naturelle. Pour les utiliser sans frais, obtenez une clé API gratuite sur Google AI Studio (sans carte bancaire).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obtenir une clé sur Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Clé API Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ex. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Êtes-vous sûr de vouloir supprimer la clé API Google AI Studio de cet appareil ?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'L\'IA vous permet de trouver des films et séries par description naturelle. Obtenez une clé API gratuite sur OpenRouter.';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obtenir une clé sur OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Clé API OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Enregistrer la clé';

  @override
  String get aiDeleteKeyButton => 'Supprimer';

  @override
  String get aiKeySaved => 'Clé API enregistrée avec succès';

  @override
  String get aiKeyCleared => 'Clé API supprimée';

  @override
  String get aiStatusNotConfigured => 'Clé API non configurée';

  @override
  String get aiModelLabel => 'Modèle d\'IA';

  @override
  String get aiModelHelper =>
      'Sélectionnez le modèle à utiliser pour les recherches et les traductions. Les modèles gratuits ne consomment pas de crédits.';

  @override
  String get aiThinkingLabel => 'Niveau de réflexion';

  @override
  String get aiThinkingHelper =>
      'Contrôle la profondeur de raisonnement du modèle. Un niveau plus élevé améliore la qualité mais peut prendre plus de temps.';

  @override
  String get aiThinkingLow => 'Faible';

  @override
  String get aiThinkingMedium => 'Moyen';

  @override
  String get aiThinkingHigh => 'Élevé';

  @override
  String get aiOpenRouterModelFreeLabel => 'Gratuit (openrouter/free)';

  @override
  String get aiOpenRouterModelAutoLabel => 'Automatique (openrouter/auto)';

  @override
  String get aiModelCustomLabel => 'Modèle personnalisé...';

  @override
  String get aiOpenRouterModelCustomHint =>
      'ex. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Supprimer';

  @override
  String get aiDeleteConfirmTitle => 'Supprimer la clé API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Êtes-vous sûr de vouloir supprimer la clé API ? OpenRouter ne permet pas de la revoir une fois créée.';

  @override
  String get searchTimeout =>
      'La recherche a pris trop de temps. Veuillez réessayer.';

  @override
  String get aiSearchTimeout =>
      'La recherche IA a expiré. Essayez une description plus courte.';

  @override
  String get aiSearchError =>
      'Une erreur est survenue lors de la recherche IA.';

  @override
  String get aiTranslationTimeout =>
      'La traduction par IA a mis trop de temps à répondre. Veuillez réessayer plus tard ou changer de modèle.';

  @override
  String get aiTranslationError =>
      'Une erreur est survenue lors de la traduction par IA. Veuillez réessayer.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Limite de requêtes atteinte. Attendez $seconds secondes avant de réessayer.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Limite de requêtes atteinte. Veuillez patienter un instant.';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour enregistrer et synchroniser vos listes et vos notes.';

  @override
  String get googleSignInButton => 'Continuer avec Google';

  @override
  String get tmdbAccount => 'Compte TMDb';

  @override
  String get tmdbImport => 'Import TMDb';

  @override
  String get tmdbImportScreenTitle => 'Import TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importez vos données TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Vous pouvez importer votre watchlist et vos notes depuis votre compte TMDb. Connectez-vous à TMDb pour continuer.';

  @override
  String get tmdbImportStartButton => 'Démarrer l\'import';

  @override
  String get tmdbImportSuccess => 'Données importées avec succès !';

  @override
  String get tmdbImportDownloadingWatchlist =>
      'Téléchargement de la watchlist...';

  @override
  String get tmdbImportDownloadingRateslist => 'Téléchargement des notes...';

  @override
  String get tmdbImportDownloadingEpisodes =>
      'Téléchargement des épisodes notés...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count titres dans la watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count titres notés';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count épisodes notés';
  }

  @override
  String get tmdbImportUploadTitle => 'Synchroniser avec le compte';

  @override
  String get tmdbImportUploading => 'Téléversement vers votre compte...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count éléments synchronisés avec votre compte';
  }

  @override
  String get tmdbImportError => 'Erreur lors de l\'importation des données';

  @override
  String get tmdbImportConsentText =>
      'L\'import ajoutera en toute sécurité vos listes et notes TMDb à votre compte MovieScout.';

  @override
  String get loginConsentText =>
      'En vous connectant, vous acceptez de stocker vos données sur les serveurs de MovieScout selon nos ';

  @override
  String get termsOfService => 'conditions d\'utilisation';

  @override
  String get andThe => ' et la ';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmMessage =>
      'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.';

  @override
  String get deleteAccountSuccess => 'Votre compte a été supprimé avec succès';

  @override
  String get deleteAccountError => 'Erreur lors de la suppression du compte';

  @override
  String get comments => 'Commentaires';

  @override
  String get addComment => 'Ajouter un commentaire';

  @override
  String get editComment => 'Modifier le commentaire';

  @override
  String get deleteComment => 'Supprimer le commentaire';

  @override
  String get writeComment => 'Écrire un commentaire...';

  @override
  String get noCommentsYet => 'Aucun commentaire pour le moment';

  @override
  String get signInToComment =>
      'Vous devez être connecté pour ajouter un commentaire.';

  @override
  String get deleteCommentConfirm =>
      'Êtes-vous sûr de vouloir supprimer votre commentaire ?';

  @override
  String get save => 'Enregistrer';

  @override
  String get you => 'Vous';

  @override
  String get followingTab => 'Abonnements';

  @override
  String get users => 'Utilisateurs';

  @override
  String get user => 'Utilisateur';

  @override
  String get follow => 'Suivre';

  @override
  String get following => 'Suivi';

  @override
  String get unfollow => 'Ne plus suivre';

  @override
  String get latestRatedTitles => 'Derniers titres notés';

  @override
  String get emptyFollowingList =>
      'Vous ne suivez aucun utilisateur pour le moment.';

  @override
  String get emptyFollowingSearchHint =>
      'Recherchez des utilisateurs pour les suivre et voir leur activité.';

  @override
  String get searchUsers => 'Rechercher des utilisateurs';

  @override
  String get searchUsersPlaceholder => 'Rechercher un utilisateur...';

  @override
  String get noUsersFound => 'Aucun utilisateur trouvé';

  @override
  String get networkErrorMessage =>
      'Impossible de se connecter au serveur. Veuillez vérifier votre connexion Internet.';

  @override
  String get publicProfileTitle => 'Profil public';

  @override
  String get publicProfileSubtitle =>
      'Activez votre profil public pour partager ce que vous regardez avec la communauté';

  @override
  String get privateProfileMessage => 'Ce profil est privé';

  @override
  String get enablePublicProfileBanner =>
      'Activez votre profil public pour partager ce que vous regardez avec la communauté. Il peut être désactivé depuis les paramètres.';

  @override
  String get enablePublicProfileButton => 'Activer le profil public';

  @override
  String get noWatchingNowTitles => 'Ne regarde aucun titre pour le moment';

  @override
  String get noRatedTitles => 'Aucun titre noté';

  @override
  String get communityTabTitle => 'Onglet communauté';

  @override
  String get communityTabSubtitle =>
      'Afficher l\'onglet communauté dans la barre de navigation';

  @override
  String get emptyFollowingCommunityHint =>
      'Vous pouvez masquer cet onglet dans les paramètres si vous ne l\'utilisez pas.';

  @override
  String get shareAppCommunityPrompt =>
      'Partagez MovieScout avec vos proches et commencez à créer votre communauté.';

  @override
  String get shareAppButton => 'Partager MovieScout';

  @override
  String get shareAppMessage =>
      'Rejoignez MovieScout pour découvrir et partager des films et des séries !';

  @override
  String get shareAppGooglePlay => 'Installez-la sur Google Play :';

  @override
  String get settingsSectionPreferences => 'Préférences de contenu';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionCommunity => 'Communauté et profil';

  @override
  String get settingsSectionTools => 'Outils et fonctionnalités';

  @override
  String get settingsSectionData => 'Données et import';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Alertes de disponibilité actives';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Alertes de disponibilité désactivées';

  @override
  String get settingsNotifySeasonComplete =>
      'Notifie lorsque la saison complète est disponible';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Notifie uniquement lors du premier épisode';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plateformes sélectionnées';
  }

  @override
  String get settingsProvidersNone => 'Aucune plateforme sélectionnée';

  @override
  String get settingsAiConfigured => 'Clé API configurée';

  @override
  String get settingsAiNotConfigured => 'Aucune clé configurée';

  @override
  String get settingsProfilePublic => 'Visible pour la communauté';

  @override
  String get settingsProfilePrivate => 'Profil privé';

  @override
  String get settingsCommunityVisible => 'Visible dans la barre de navigation';

  @override
  String get settingsCommunityHidden => 'Masquée';

  @override
  String get settingsEditVisible => 'Visibles sur les fiches';

  @override
  String get settingsEditHidden => 'Masqués';

  @override
  String get settingsImdbSubtitle => 'Fichier CSV (watchlist et notes)';

  @override
  String get settingsTmdbSubtitle => 'Watchlist et notes';

  @override
  String get settingsDeleteAccountSubtitle => 'Action irréversible';

  @override
  String get understood => 'Compris';

  @override
  String get settingsInfoProvidersTitle => 'Plateformes de streaming';

  @override
  String get settingsInfoProvidersIntro =>
      'Comment MovieScout utilise-t-il vos plateformes ?';

  @override
  String get settingsInfoProvidersItem1Title => 'Alertes de disponibilité';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'MovieScout met à jour régulièrement les titres de votre watchlist depuis TMDb (avec les données de diffusion fournies par JustWatch). S\'il est disponible sur l\'une de vos plateformes sélectionnées ici, vous recevez une notification.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtre dans les recherches';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtrez rapidement le catalogue pour ne voir que le contenu disponible avec vos abonnements actifs.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catalogue régional';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'La disponibilité s\'adapte automatiquement au pays sélectionné dans les paramètres.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Comment fonctionnent les notifications ?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Alertes automatiques de disponibilité';

  @override
  String get settingsInfoNotificationsItem1Title => 'Sorties de la watchlist';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Recevez une alerte lorsqu\'un titre de votre watchlist devient disponible sur vos plateformes sélectionnées.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Nouvelles saisons de séries';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Par défaut, vous êtes averti dès le premier épisode. Si \'Saison complète\' est activé, l\'alerte attend la diffusion de tous les épisodes.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Vérifications en arrière-plan';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'MovieScout recherche les nouveautés régulièrement, silencieusement et sans vider votre batterie.';

  @override
  String get settingsInfoAiTitle => 'Intelligence Artificielle';

  @override
  String get settingsInfoAiIntro =>
      'Améliorations des traductions et recherches de titres';

  @override
  String get settingsInfoAiItem1Title => 'Traductions contextuelles';

  @override
  String get settingsInfoAiItem1Desc =>
      'Génère des traductions naturelles pour les synopsis et titres adaptées au contexte cinématographique lorsqu\'ils manquent dans votre langue.';

  @override
  String get settingsInfoAiItem2Title => 'Recherche intelligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Trouvez des films en décrivant des scènes, intrigues ou personnages même sans vous souvenir du titre.';

  @override
  String get settingsInfoAiItem3Title => 'Clé privée et sécurisée';

  @override
  String get settingsInfoAiItem3Desc =>
      'Votre clé API est stockée de manière sécurisée et privée uniquement sur votre appareil.';

  @override
  String get settingsInfoAiNote =>
      'Important : Les modèles d\'IA gratuits peuvent présenter des temps de réponse plus longs ou des limites temporaires de requêtes.';

  @override
  String get settingsInfoProfileTitle => 'Profil Public & Communauté';

  @override
  String get settingsInfoProfileIntro =>
      'L\'aspect communautaire de MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Partagez votre activité';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permet aux autres utilisateurs de trouver votre profil, de vous suivre et de voir ce que vous regardez et notez.';

  @override
  String get settingsInfoProfileItem2Title => 'Confidentialité sous contrôle';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Passez en mode privé à tout moment. Seuls les titres et notes publics sont partagés, jamais vos données personnelles.';

  @override
  String get settingsInfoProfileItem3Title => 'Onglet communauté';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Affichez ou masquez l\'onglet communauté dans la barre de navigation selon vos préférences.';

  @override
  String get settingsInfoEditTitle => 'Collaboration et modification sur TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Aidez à enrichir la base de données ouverte et à améliorer les informations.';

  @override
  String get settingsInfoEditItem1Title => 'Accès direct depuis la fiche';

  @override
  String get settingsInfoEditItem1Desc =>
      'Affiche une icône de crayon sur les fiches de films et séries pour accéder directement à leur page de modification.';

  @override
  String get settingsInfoEditItem2Title => 'Communauté et données ouvertes';

  @override
  String get settingsInfoEditItem2Desc =>
      'Toutes les informations de MovieScout proviennent de The Movie Database (TMDb), un projet collaboratif mondial.';

  @override
  String get settingsInfoEditItem3Title =>
      'Amélioration des contenus et traductions';

  @override
  String get settingsInfoEditItem3Desc =>
      'Vous pouvez ajouter ou corriger des titres, synopsis et détails dans n\'importe quelle langue.';

  @override
  String get settingsInfoEditNote =>
      'Pour modifier du contenu sur TMDb, vous devez simplement vous connecter avec un compte gratuit sur themoviedb.org.';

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
  String get discoveryDurationShort => 'Films courts (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Courts-métrages (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Uniquement disponibles sur vos plateformes';

  @override
  String get noProvidersSelectedPrompt =>
      'Sélectionnez vos plateformes pour voir uniquement les titres disponibles maintenant.';

  @override
  String get emptyWatchlistTitle => 'Votre liste est vide';

  @override
  String get emptyWatchlistMessage =>
      'Enregistrez les films et séries que vous souhaitez regarder plus tard.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Connectez-vous pour enregistrer votre liste et la synchroniser sur tous vos appareils.';

  @override
  String get emptySearchTitle => 'Aucun résultat';

  @override
  String get emptySearchMessage =>
      'Aucun titre ni personne ne correspond à votre recherche. Vérifiez l\'orthographe ou essayez d\'autres mots-clés.';

  @override
  String get emptyDiscoveryTitle => 'Aucun titre trouvé';

  @override
  String get emptyDiscoveryMessage =>
      'Aucun titre ne correspond à tous les filtres sélectionnés. Essayez d\'ajuster ou de supprimer certains filtres.';

  @override
  String get emptyRatesMessage =>
      'Notez les films et séries que vous avez vus pour vous souvenir de votre avis et recevoir de meilleures recommandations.';

  @override
  String get emptyFollowingGuestTitle => 'Rejoignez la communauté';

  @override
  String get emptyFollowingGuestMessage =>
      'Connectez-vous pour suivre d\'autres utilisateurs, découvrir ce qu\'ils regardent et partager vos avis.';

  @override
  String get existingTranslation => 'Traduction existante';

  @override
  String otherTranslations(Object count) {
    return 'Autres traductions ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Aucun prompt optimisé pour $language pour l\'instant (l\'anglais sera utilisé).';
  }

  @override
  String get aiPromptRequestButton => 'Demander';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Demande de prompt IA : $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Bonjour,\n\nJe souhaite demander un prompt de traduction IA optimisé pour $language ($code).\n\nSi besoin, je serais également ravi de collaborer à la rédaction ou à la relecture du prompt dans cette langue.';
  }

  @override
  String get applyTranslationToTmdb => 'Ouvrir sur TMDb et remplir';

  @override
  String get tmdbEditPageTitle => 'Modifier sur TMDb';

  @override
  String get tmdbInjectTranslation => 'Remplir les champs';

  @override
  String get tmdbEditLoginRequired =>
      'Connectez-vous à TMDb ; les champs seront remplis automatiquement une fois la page d\'édition chargée.';

  @override
  String get tmdbTranslationInjected =>
      'Champs remplis avec la traduction. Vérifiez et enregistrez vos modifications sur TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Les champs d\'édition n\'ont pas été détectés ici. Ouvrez les champs de traduction et appuyez sur Remplir les champs.';

  @override
  String get sessionExpiredMessage =>
      'Votre session s\'est fermée de manière inattendue. Veuillez vous reconnecter.';

  @override
  String get tmdbSaveTranslation => 'Enregistrer sur TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Le bouton d\'enregistrement est introuvable sur cette page.';

  @override
  String get emptyNotificationsTitle => 'Aucune notification';

  @override
  String get emptyNotificationsMessage =>
      'Vous verrez ici les alertes lorsque des titres de votre liste seront disponibles ou qu\'une nouvelle saison sortira.';

  @override
  String get emptyRegionsFound => 'Aucune région trouvée';

  @override
  String get emptyTranslationsTitle => 'Aucune traduction';

  @override
  String get emptyTranslationsMessage =>
      'Aucune traduction enregistrée n\'a été trouvée pour ce titre.';

  @override
  String get emptyCreditsTitle => 'Aucun crédit';

  @override
  String get emptyCreditsMessage =>
      'Aucun film ni série n\'a été trouvé pour cette personne dans cette section.';

  @override
  String get emptyPeopleFound => 'Aucune personne trouvée';

  @override
  String get retry => 'Réessayer';

  @override
  String get publicCommentTitle => 'Commentaire public';

  @override
  String get privateCommentTitle => 'Commentaire privé';

  @override
  String get publicCommentSubtitle => 'Visible par tout le monde';

  @override
  String get privateCommentSubtitle => 'Visible uniquement par vous';

  @override
  String get publicCommentBadge => 'Public';

  @override
  String get privateCommentBadge => 'Privé';

  @override
  String get discardChangesTitle => 'Ignorer les modifications ?';

  @override
  String get discardChangesMessage =>
      'Vous avez des modifications non enregistrées. Si vous quittez maintenant, elles seront perdues.';

  @override
  String get discard => 'Ignorer';

  @override
  String get makeCommentPublic => 'Rendre public';

  @override
  String get makeCommentPrivate => 'Rendre privé';

  @override
  String get loginOrDivider => 'ou';

  @override
  String get emailAddressLabel => 'Adresse e-mail';

  @override
  String get emailAddressHint => 'nom@exemple.com';

  @override
  String get emailInvalidError => 'Saisissez une adresse e-mail valide.';

  @override
  String get otpSendCodeButton => 'Recevoir un code par e-mail';

  @override
  String get otpCodeLabel => 'Code de vérification';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Nous avons envoyé un code à 8 chiffres à $email.';
  }

  @override
  String get otpVerifyButton => 'Vérifier et se connecter';

  @override
  String get otpResendButton => 'Renvoyer le code';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Changer d\'e-mail';

  @override
  String get otpInvalidCodeError => 'Le code est invalide ou a expiré.';

  @override
  String get otpSendFailedError =>
      'Impossible d\'envoyer le code. Veuillez réessayer plus tard.';

  @override
  String get otpRateLimitError =>
      'Trop de tentatives. Veuillez patienter avant de réessayer.';

  @override
  String get editUsernameTitle => 'Nom d\'utilisateur';

  @override
  String get editUsernameHint => 'Comment les autres utilisateurs vous verront';

  @override
  String get usernameInvalidError =>
      'Saisissez un nom d\'utilisateur valide (50 caractères max.).';

  @override
  String get usernameUpdatedSuccess => 'Nom d\'utilisateur mis à jour';

  @override
  String get usernameNotSet => 'Non défini';

  @override
  String otpEmailSubject(Object code) {
    return 'Votre code de connexion MovieScout : $code';
  }

  @override
  String get otpEmailHeading => 'Code de vérification';

  @override
  String get otpEmailIntro =>
      'Saisissez ce code à 8 chiffres dans MovieScout pour vous connecter :';

  @override
  String get otpEmailExpiry =>
      'Ce code expirera bientôt. Si vous n\'êtes pas à l\'origine de cette demande, vous pouvez ignorer cet e-mail.';

  @override
  String get otpEmailFooter => 'L\'équipe MovieScout';

  @override
  String get otpEmailMadeIn => 'Fait avec ❤️ depuis Barcelone';

  @override
  String get avatarChangeButton => 'Changer la photo';

  @override
  String get avatarRemoveButton => 'Supprimer la photo';

  @override
  String get avatarUpdatedSuccess => 'Photo de profil mise à jour';

  @override
  String get avatarRemovedSuccess => 'Photo de profil supprimée';

  @override
  String get avatarUploadError =>
      'Impossible de mettre à jour la photo de profil.';

  @override
  String get avatarTooLargeError =>
      'L\'image est trop volumineuse (max. 200 Ko après compression).';

  @override
  String get avatarInvalidTypeError =>
      'Format d\'image non pris en charge. Utilisez JPG, PNG ou WebP.';
}
