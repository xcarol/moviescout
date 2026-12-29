// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get notificationDownloadingTitle => 'Baixando detalhes do título';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Obtendo dados dos títulos ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Atualizando plataformas';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Verificando disponibilidade ($progress/$total)...';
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
  String get selectLanguage => 'Selecionar idioma';

  @override
  String get messageEmptyLogin => 'Entrar no MovieScout';

  @override
  String get searchAiHint =>
      'Descreva o filme ou série que você está procurando...';

  @override
  String get searchBarHint => 'Filmes, séries, pessoas...';

  @override
  String get searchAiTooltip => 'Busca Inteligente (IA)';

  @override
  String get searchTitle => 'Pesquisar';

  @override
  String get searchPerson => 'Pesquisar por alguém';

  @override
  String get gallery => 'Galeria';

  @override
  String get searchProvider => 'Pesquisar uma plataforma';

  @override
  String get trailer => 'Trailer';

  @override
  String get includeGenres => 'Incluir';

  @override
  String get excludeGenres => 'Excluir';

  @override
  String get pressBackAgainToExit => 'Pressione voltar novamente para sair';

  @override
  String get back => 'Voltar';

  @override
  String get username => 'Nome de usuário';

  @override
  String get anonymousUser => 'Usuário anônimo';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get login => 'Entrar';

  @override
  String get logout => 'Sair';

  @override
  String get loginSuccess => 'Login realizado com sucesso.';

  @override
  String get loginFailed => 'Nome de usuário ou senha incorretos.';

  @override
  String get logoutSuccess => 'Desconectado com sucesso.';

  @override
  String get loginToTmdb => 'Entrar no TMDb';

  @override
  String get completeLoginToTmdb => 'Concluir processo de login';

  @override
  String get signInToWatchlist =>
      'Você precisa estar conectado para adicionar títulos.';

  @override
  String get tvShow => 'Série';

  @override
  String get movie => 'Filme';

  @override
  String get select => 'Selecionar';

  @override
  String get imdbImport => 'Importação IMDb';

  @override
  String get imdbImportHint => 'Selecione um arquivo CSV exportado do IMDb';

  @override
  String get imdbImportWatchlist => 'Importar Watchlist';

  @override
  String get imdbImportRateslist => 'Importar avaliações';

  @override
  String get missingDescription => 'Sem descrição';

  @override
  String get flatrateProviders => 'Streaming';

  @override
  String get rentProviders => 'Aluguel';

  @override
  String get buyProviders => 'Comprar';

  @override
  String get freeProviders => 'Grátis';

  @override
  String get adsProviders => 'Com anúncios';

  @override
  String get allTypes => 'Títulos';

  @override
  String get movies => 'Filmes';

  @override
  String get tvshows => 'Séries';

  @override
  String get miniseries => 'Minisséries';

  @override
  String get collection => 'Coleção';

  @override
  String get seeCollection => 'Ver coleção';

  @override
  String get sortAlphabetically => 'Alfabética';

  @override
  String get sortRating => 'Avaliação';

  @override
  String get sortUserRating => 'Minha avaliação';

  @override
  String get sortReleaseDate => 'Data de lançamento';

  @override
  String get sortRuntime => 'Duração';

  @override
  String get sortDateRated => 'Data da avaliação';

  @override
  String get sortRelevance => 'Relevância';

  @override
  String get sortAddedOrder => 'Data de adição';

  @override
  String get genres => 'Gêneros';

  @override
  String get titles => 'Títulos';

  @override
  String get rate_date => 'Data da avaliação';

  @override
  String get your_rate => 'Sua avaliação';

  @override
  String get reset_rate => 'Limpar avaliação';

  @override
  String get emptyRates => 'Você ainda não avaliou nenhum título.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Marcar como visto';

  @override
  String get ratedOnly => 'Avaliados';

  @override
  String get seenOnly => 'Vistos';

  @override
  String get followingOnly => 'Seguindo';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Avaliados';

  @override
  String get yes => 'Sim';

  @override
  String get cancel => 'Cancelar';

  @override
  String get originaTitle => 'Título original';

  @override
  String get originalLanguage => 'Idioma original';

  @override
  String get originCountry => 'País';

  @override
  String get defaultScheme => 'Padrão';

  @override
  String get about => 'Sobre...';

  @override
  String get aboutDescription =>
      'O MovieScout é seu rastreador de filmes e séries desenvolvido com TMDb, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Visite o projeto no ';

  @override
  String get apiDisclaimer =>
      'Este produto usa a API do TMDb, mas não é endossado ou certificado pelo TMDb.';

  @override
  String get privacyDisclaimerPrefix => 'Leia a ';

  @override
  String get privacyDisclaimer => 'política de privacidade';

  @override
  String get recommended => 'Recomendados';

  @override
  String get providersTitle => 'Plataformas de streaming';

  @override
  String get providers => 'Plataformas';

  @override
  String get filterByProviders => 'Apenas disponíveis';

  @override
  String get noProvidersAvailable => 'Nenhuma plataforma disponível';

  @override
  String get discoverlistTitle => 'Descobrir';

  @override
  String get notReleasedYet => 'Ainda não lançado';

  @override
  String get unknownDuration => 'Duração não informada.';

  @override
  String get cast => 'Elenco';

  @override
  String get crew => 'Equipe técnica';

  @override
  String get seeThemAll => 'Ver todos';

  @override
  String get ratedCredits => 'Créditos avaliados';

  @override
  String get birthDate => 'Data de nascimento';

  @override
  String get deathDate => 'Data de falecimento';

  @override
  String get placeOfBirth => 'Local de nascimento';

  @override
  String get years => 'Anos';

  @override
  String get job => 'Cargo';

  @override
  String get department => 'Departamento';

  @override
  String get watchingNow => 'Assistindo agora';

  @override
  String get pinLimitReached => 'Você atingiu o limite de 5 títulos fixados.';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

  @override
  String get notificationTitle => 'Já disponível!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title já está disponível no $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'Nova temporada!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nova temporada de $title disponível no $provider.';
  }

  @override
  String get selectRegion => 'Selecionar região';

  @override
  String get searchRegion => 'Pesquisar região';

  @override
  String get regionAuto => 'Detecção automática (IP)';

  @override
  String get shareLink => 'Compartilhar';

  @override
  String get director => 'Diretor';

  @override
  String get creator => 'Criador';

  @override
  String get writer => 'Roteirista';

  @override
  String seasonsCount(Object count) {
    return '$count temps.';
  }

  @override
  String get notifications => 'Notificações';

  @override
  String get notificationsPermissionRequired =>
      'Você precisa permitir notificações nas configurações do sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Para receber atualizações sobre disponibilidade de filmes e novas temporadas, ative as notificações.';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get settings => 'Configurações';

  @override
  String get errorMessageGeneric =>
      'Ocorreu um erro. Tente novamente mais tarde.';

  @override
  String get notificationsHistory => 'Últimas notificações';

  @override
  String get notifyCompleteSeason => 'Notificar temporada completa';

  @override
  String get episodes => 'Episódios';

  @override
  String get selectSeason => 'Ver temporadas';

  @override
  String seasonLabel(Object count) {
    return 'Temporada $count';
  }

  @override
  String get notifyTitle => 'Notificar novas temporadas';

  @override
  String get notifyMessage =>
      'Deseja ser notificado quando uma nova temporada for lançada?';

  @override
  String get no => 'Não';

  @override
  String get none => 'Nenhum';

  @override
  String get results => 'Resultados';

  @override
  String inRoleContext(Object context) {
    return ' em $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episódio $count';
  }

  @override
  String get edit => 'Editar';

  @override
  String get showEditContent => 'Mostrar botão de edição';

  @override
  String get translations => 'Traduções';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get close => 'Fechar';

  @override
  String get autoTranslation => 'Tradução automática';

  @override
  String get originalText => 'Texto original';

  @override
  String get addToHomeScreen => 'Adicionar à tela inicial';

  @override
  String get shortcutFailed => 'Falha ao adicionar atalho';

  @override
  String get rate => 'Avaliar';

  @override
  String get watchOn => 'Mais informações';

  @override
  String get status => 'Status';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Inteligência Artificial';

  @override
  String get aiSettingsSubtitle => 'Busca inteligente e recursos de IA';

  @override
  String get aiProviderLabel => 'Provedor de IA';

  @override
  String get aiGoogleSettingsDescription =>
      'A IA permite encontrar filmes e séries através de descrições naturais. Para usá-la sem custos, obtenha uma chave de API gratuita no Google AI Studio (sem necessidade de cartão).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obter chave no Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Chave de API do Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ex. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Tem certeza de que deseja excluir a chave de API do Google AI Studio deste dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'A IA permite encontrar filmes e séries através de descrições naturais. Obtenha uma chave de API gratuita no OpenRouter.';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obter chave no OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Chave de API OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Salvar chave';

  @override
  String get aiDeleteKeyButton => 'Excluir';

  @override
  String get aiKeySaved => 'Chave de API salva com sucesso';

  @override
  String get aiKeyCleared => 'Chave de API excluída';

  @override
  String get aiStatusNotConfigured => 'Chave de API não configurada';

  @override
  String get aiModelLabel => 'Modelo de IA';

  @override
  String get aiModelHelper =>
      'Selecione o modelo a utilizar para pesquisas e traduções. Os modelos gratuitos não consomem créditos.';

  @override
  String get aiThinkingLabel => 'Nível de raciocínio';

  @override
  String get aiThinkingHelper =>
      'Controla a profundidade de raciocínio do modelo. Níveis mais altos melhoram a qualidade, mas podem demorar mais.';

  @override
  String get aiThinkingLow => 'Baixo';

  @override
  String get aiThinkingMedium => 'Médio';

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
      'ex. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Excluir';

  @override
  String get aiDeleteConfirmTitle => 'Excluir chave de API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Tem certeza de que deseja excluir a chave de API? O OpenRouter não permite visualizá-la novamente após a criação.';

  @override
  String get searchTimeout =>
      'A busca demorou muito para responder. Tente novamente.';

  @override
  String get aiSearchTimeout =>
      'A busca com IA expirou. Tente uma descrição mais curta.';

  @override
  String get aiSearchError => 'Ocorreu um erro durante a busca com IA.';

  @override
  String get aiTranslationTimeout =>
      'A tradução com IA demorou muito para responder. Tente novamente mais tarde ou mude de modelo.';

  @override
  String get aiTranslationError =>
      'Ocorreu um erro durante a tradução com IA. Tente novamente.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Limite da API atingido. Aguarde $seconds segundos antes de tentar novamente.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Limite da API atingido. Aguarde um momento.';

  @override
  String get signInWithGoogle => 'Entrar com o Google';

  @override
  String get loginSubtitle =>
      'Entre para salvar e sincronizar suas listas e avaliações.';

  @override
  String get googleSignInButton => 'Continuar com o Google';

  @override
  String get tmdbAccount => 'Conta do TMDb';

  @override
  String get tmdbImport => 'Importação TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importação TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importe seus dados do TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Você pode importar sua watchlist e avaliações da sua conta do TMDb. Faça login no TMDb para continuar.';

  @override
  String get tmdbImportStartButton => 'Iniciar importação';

  @override
  String get tmdbImportSuccess => 'Dados importados com sucesso!';

  @override
  String get tmdbImportDownloadingWatchlist => 'Baixando watchlist...';

  @override
  String get tmdbImportDownloadingRateslist => 'Baixando avaliações...';

  @override
  String get tmdbImportDownloadingEpisodes => 'Baixando episódios avaliados...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count títulos na watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count títulos avaliados';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episódios avaliados';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronizar com a conta';

  @override
  String get tmdbImportUploading => 'Enviando para sua conta...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count itens sincronizados com sua conta';
  }

  @override
  String get tmdbImportError => 'Erro ao importar dados';

  @override
  String get tmdbImportConsentText =>
      'A importação adicionará com segurança suas listas e notas do TMDb à sua conta do MovieScout.';

  @override
  String get loginConsentText =>
      'Ao entrar, você concorda em armazenar seus dados nos servidores do MovieScout conforme nossos ';

  @override
  String get termsOfService => 'termos de serviço';

  @override
  String get andThe => ' e a ';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountConfirmTitle => 'Excluir conta';

  @override
  String get deleteAccountConfirmMessage =>
      'Tem certeza de que deseja excluir sua conta? Esta ação é irreversível.';

  @override
  String get deleteAccountSuccess => 'Sua conta foi excluída com sucesso';

  @override
  String get deleteAccountError => 'Erro ao excluir conta';

  @override
  String get comments => 'Comentários';

  @override
  String get addComment => 'Adicionar comentário';

  @override
  String get editComment => 'Editar comentário';

  @override
  String get deleteComment => 'Excluir comentário';

  @override
  String get writeComment => 'Escreva um comentário...';

  @override
  String get noCommentsYet => 'Nenhum comentário ainda';

  @override
  String get signInToComment =>
      'Você precisa estar conectado para adicionar um comentário.';

  @override
  String get deleteCommentConfirm =>
      'Tem certeza de que deseja excluir seu comentário?';

  @override
  String get save => 'Salvar';

  @override
  String get you => 'Você';

  @override
  String get followingTab => 'Seguindo';

  @override
  String get users => 'Usuários';

  @override
  String get user => 'Usuário';

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'Seguindo';

  @override
  String get unfollow => 'Deixar de seguir';

  @override
  String get latestRatedTitles => 'Últimos títulos avaliados';

  @override
  String get emptyFollowingList =>
      'Você ainda não está seguindo nenhum usuário.';

  @override
  String get emptyFollowingSearchHint =>
      'Pesquise usuários para segui-los e ver suas atividades.';

  @override
  String get searchUsers => 'Pesquisar usuários';

  @override
  String get searchUsersPlaceholder => 'Pesquisar um usuário...';

  @override
  String get noUsersFound => 'Nenhum usuário encontrado';

  @override
  String get networkErrorMessage =>
      'Não foi possível conectar ao servidor. Verifique sua conexão com a internet.';

  @override
  String get publicProfileTitle => 'Perfil público';

  @override
  String get publicProfileSubtitle =>
      'Ative seu perfil público para compartilhar o que você assiste com a comunidade';

  @override
  String get privateProfileMessage => 'Este perfil é privado';

  @override
  String get enablePublicProfileBanner =>
      'Ative seu perfil público para compartilhar o que você assiste com a comunidade. Pode ser desativado nas configurações.';

  @override
  String get enablePublicProfileButton => 'Ativar perfil público';

  @override
  String get noWatchingNowTitles =>
      'Não está assistindo a nenhum título no momento';

  @override
  String get noRatedTitles => 'Nenhum título avaliado';

  @override
  String get communityTabTitle => 'Aba da comunidade';

  @override
  String get communityTabSubtitle =>
      'Mostrar a aba da comunidade na barra de navegação';

  @override
  String get emptyFollowingCommunityHint =>
      'Você pode ocultar esta aba nas configurações se não a usar.';

  @override
  String get shareAppCommunityPrompt =>
      'Compartilhe o MovieScout com seus conhecidos e comece a criar sua comunidade.';

  @override
  String get shareAppButton => 'Compartilhar MovieScout';

  @override
  String get shareAppMessage =>
      'Junte-se ao MovieScout para descobrir e compartilhar filmes e séries!';

  @override
  String get shareAppGooglePlay => 'Instale no Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferências de conteúdo';

  @override
  String get settingsSectionNotifications => 'Notificações';

  @override
  String get settingsSectionCommunity => 'Comunidade e perfil';

  @override
  String get settingsSectionTools => 'Ferramentas e funcionalidades';

  @override
  String get settingsSectionData => 'Dados e importação';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Alertas de disponibilidade ativos';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Alertas de disponibilidade desativados';

  @override
  String get settingsNotifySeasonComplete =>
      'Notifica quando a temporada está completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Notifica apenas na estreia do primeiro episódio';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataformas selecionadas';
  }

  @override
  String get settingsProvidersNone => 'Nenhuma plataforma selecionada';

  @override
  String get settingsAiConfigured => 'Chave de API configurada';

  @override
  String get settingsAiNotConfigured => 'Nenhuma chave configurada';

  @override
  String get settingsProfilePublic => 'Visível para a comunidade';

  @override
  String get settingsProfilePrivate => 'Perfil privado';

  @override
  String get settingsCommunityVisible => 'Visível na barra de navegação';

  @override
  String get settingsCommunityHidden => 'Oculta';

  @override
  String get settingsEditVisible => 'Visíveis nas fichas';

  @override
  String get settingsEditHidden => 'Ocultos';

  @override
  String get settingsImdbSubtitle =>
      'Ficheiro CSV (lista de acompanhamento e avaliações)';

  @override
  String get settingsTmdbSubtitle => 'Lista de acompanhamento e avaliações';

  @override
  String get settingsDeleteAccountSubtitle => 'Ação irreversível';

  @override
  String get understood => 'Entendido';

  @override
  String get settingsInfoProvidersTitle => 'Plataformas de streaming';

  @override
  String get settingsInfoProvidersIntro =>
      'Como o MovieScout utiliza as suas plataformas?';

  @override
  String get settingsInfoProvidersItem1Title => 'Alertas de disponibilidade';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'O MovieScout atualiza periodicamente cada título da sua lista a partir do TMDb (com dados de disponibilidade do JustWatch). Se for exibido numa das plataformas selecionadas aqui, recebe uma notificação.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro em pesquisas';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtre rapidamente o catálogo para ver apenas o conteúdo disponível nas suas subscrições ativas.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catálogo regional';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'A disponibilidade adapta-se automaticamente ao país selecionado nas definições.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Como funcionam as notificações?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Alertas automáticos de disponibilidade';

  @override
  String get settingsInfoNotificationsItem1Title => 'Lançamentos na lista';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Receba um alerta quando um título da sua lista estiver disponível nas suas plataformas selecionadas.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Novas temporadas de séries';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Por predefinição, avisamos na estreia do primeiro episódio. Se ativar \'Temporada completa\', o alerta aguarda a transmissão de todos os episódios.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Verificações em segundo plano';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'O MovieScout verifica novidades periodicamente de forma silenciosa e sem gastar bateria.';

  @override
  String get settingsInfoAiTitle => 'Inteligência Artificial';

  @override
  String get settingsInfoAiIntro =>
      'Melhorias na pesquisa e tradução de títulos';

  @override
  String get settingsInfoAiItem1Title => 'Traduções contextuais';

  @override
  String get settingsInfoAiItem1Desc =>
      'Gera traduções naturais para sinopses e títulos adaptadas ao tom cinematográfico quando não estão disponíveis no seu idioma.';

  @override
  String get settingsInfoAiItem2Title => 'Pesquisa inteligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Encontre filmes descrevendo cenas, enredos ou personagens mesmo sem se lembrar do título.';

  @override
  String get settingsInfoAiItem3Title => 'Chave privada e segura';

  @override
  String get settingsInfoAiItem3Desc =>
      'A sua chave de API é armazenada de forma segura e privada apenas no seu dispositivo.';

  @override
  String get settingsInfoAiNote =>
      'Importante: Os modelos gratuitos de IA podem ter tempos de resposta mais lentos ou limites temporários de pedidos.';

  @override
  String get settingsInfoProfileTitle => 'Perfil Público e Comunidade';

  @override
  String get settingsInfoProfileIntro => 'A dimensão social do MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Partilhe a sua atividade';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permite que outros utilizadores encontrem o seu perfil, o sigam e vejam o que está a ver e as suas avaliações.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacidade sob controlo';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Alterne para o modo privado a qualquer momento. Apenas títulos e avaliações públicas são partilhados, nunca dados pessoais.';

  @override
  String get settingsInfoProfileItem3Title => 'Aba da comunidade';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Mostre ou oculte a aba da comunidade na barra de navegação inferior de acordo com a sua preferência.';

  @override
  String get settingsInfoEditTitle => 'Colaboração e edição no TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Ajude a expandir a base de dados aberta e a melhorar as informações.';

  @override
  String get settingsInfoEditItem1Title =>
      'Acesso direto a partir dos detalhes';

  @override
  String get settingsInfoEditItem1Desc =>
      'Mostra um ícone de lápis nas páginas de filmes e séries para aceder diretamente à edição no TMDb.';

  @override
  String get settingsInfoEditItem2Title => 'Comunidade e dados abertos';

  @override
  String get settingsInfoEditItem2Desc =>
      'Todas as informações do MovieScout vêm do The Movie Database (TMDb), um projeto colaborativo da comunidade.';

  @override
  String get settingsInfoEditItem3Title => 'Melhoria de conteúdos e traduções';

  @override
  String get settingsInfoEditItem3Desc =>
      'Pode adicionar ou corrigir títulos, sinopses e detalhes em qualquer idioma para benefício de todos.';

  @override
  String get settingsInfoEditNote =>
      'Para editar conteúdo no TMDb, só precisa de iniciar sessão com uma conta gratuita em themoviedb.org.';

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
  String get discoveryDurationShort => 'Filmes curtos (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Curtas-metragens (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Apenas disponíveis nas suas plataformas';

  @override
  String get noProvidersSelectedPrompt =>
      'Seleciona as tuas plataformas para ver apenas títulos disponíveis agora.';

  @override
  String get emptyWatchlistTitle => 'Sua lista está vazia';

  @override
  String get emptyWatchlistMessage =>
      'Salve os filmes e séries que você quer assistir mais tarde.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Faça login para salvar sua lista e sincronizá-la em todos os seus dispositivos.';

  @override
  String get emptySearchTitle => 'Nenhum resultado';

  @override
  String get emptySearchMessage =>
      'Nenhum título ou pessoa encontrado. Verifique a ortografia ou tente outras palavras-chave.';

  @override
  String get emptyDiscoveryTitle => 'Nenhum título encontrado';

  @override
  String get emptyDiscoveryMessage =>
      'Nenhum título corresponde a todos os filtros selecionados. Tente ajustar ou remover alguns filtros.';

  @override
  String get emptyRatesMessage =>
      'Avalie os filmes e séries que você assistiu para lembrar o que achou deles e receber recomendações melhores.';

  @override
  String get emptyFollowingGuestTitle => 'Conecte-se com a comunidade';

  @override
  String get emptyFollowingGuestMessage =>
      'Faça login para seguir outros usuários, descobrir o que estão assistindo e compartilhar avaliações.';

  @override
  String get existingTranslation => 'Tradução existente';

  @override
  String otherTranslations(Object count) {
    return 'Outras traduções ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Ainda não há um prompt otimizado para $language (será usado o inglês).';
  }

  @override
  String get aiPromptRequestButton => 'Solicitar';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Solicitação de prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Olá,\n\nGostaria de solicitar um prompt de tradução por IA otimizado para $language ($code).\n\nSe quiserem, também fico à disposição para colaborar na redação ou revisão do prompt nesse idioma.';
  }

  @override
  String get applyTranslationToTmdb => 'Abrir no TMDb e preencher';

  @override
  String get tmdbEditPageTitle => 'Editar no TMDb';

  @override
  String get tmdbInjectTranslation => 'Preencher campos';

  @override
  String get tmdbEditLoginRequired =>
      'Entre no TMDb; os campos serão preenchidos automaticamente quando a página de edição carregar.';

  @override
  String get tmdbTranslationInjected =>
      'Campos preenchidos com a tradução. Revise e salve as alterações no TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Campos de edição não detectados aqui. Abra os campos de tradução e toque em Preencher campos.';

  @override
  String get sessionExpiredMessage =>
      'Sua sessão foi encerrada inesperadamente. Por favor, faça login novamente.';

  @override
  String get tmdbSaveTranslation => 'Salvar no TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Botão de salvar não encontrado nesta página.';

  @override
  String get emptyNotificationsTitle => 'Nenhuma notificação';

  @override
  String get emptyNotificationsMessage =>
      'Você verá alertas aqui quando títulos da sua lista ficarem disponíveis ou uma nova temporada estrear.';

  @override
  String get emptyRegionsFound => 'Nenhuma região encontrada';

  @override
  String get emptyTranslationsTitle => 'Sem traduções';

  @override
  String get emptyTranslationsMessage =>
      'Nenhuma tradução registrada foi encontrada para este título.';

  @override
  String get emptyCreditsTitle => 'Nenhum crédito';

  @override
  String get emptyCreditsMessage =>
      'Nenhum filme ou série foi encontrado para esta pessoa nesta seção.';

  @override
  String get emptyPeopleFound => 'Nenhuma pessoa encontrada';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get publicCommentTitle => 'Comentário público';

  @override
  String get privateCommentTitle => 'Comentário privado';

  @override
  String get publicCommentSubtitle => 'Visível para todos';

  @override
  String get privateCommentSubtitle => 'Visível apenas para você';

  @override
  String get publicCommentBadge => 'Público';

  @override
  String get privateCommentBadge => 'Privado';

  @override
  String get discardChangesTitle => 'Descartar alterações?';

  @override
  String get discardChangesMessage =>
      'Você tem alterações não salvas. Se sair agora, elas serão perdidas.';

  @override
  String get discard => 'Descartar';

  @override
  String get makeCommentPublic => 'Tornar público';

  @override
  String get makeCommentPrivate => 'Tornar privado';

  @override
  String get loginOrDivider => 'ou';

  @override
  String get emailAddressLabel => 'E-mail';

  @override
  String get emailAddressHint => 'nome@exemplo.com';

  @override
  String get emailInvalidError => 'Digite um e-mail válido.';

  @override
  String get otpSendCodeButton => 'Receber código por e-mail';

  @override
  String get otpCodeLabel => 'Código de verificação';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Enviamos um código de 8 dígitos para $email.';
  }

  @override
  String get otpVerifyButton => 'Verificar e entrar';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reenviar em $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Alterar e-mail';

  @override
  String get otpInvalidCodeError => 'O código é inválido ou expirou.';

  @override
  String get otpSendFailedError =>
      'Não foi possível enviar o código. Tente novamente mais tarde.';

  @override
  String get otpRateLimitError =>
      'Muitas tentativas. Aguarde um momento antes de tentar novamente.';

  @override
  String get editUsernameTitle => 'Nome de usuário';

  @override
  String get editUsernameHint => 'Como outros usuários verão você';

  @override
  String get usernameInvalidError =>
      'Digite um nome de usuário válido (máx. 50 caracteres).';

  @override
  String get usernameUpdatedSuccess => 'Nome de usuário atualizado';

  @override
  String get usernameNotSet => 'Não definido';

  @override
  String otpEmailSubject(Object code) {
    return 'Seu código de acesso ao MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Código de verificação';

  @override
  String get otpEmailIntro =>
      'Digite este código de 8 dígitos no MovieScout para entrar:';

  @override
  String get otpEmailExpiry =>
      'Este código expirará em breve. Se você não solicitou este e-mail, pode ignorá-lo.';

  @override
  String get otpEmailFooter => 'A equipe do MovieScout';

  @override
  String get otpEmailMadeIn => 'Feito com ❤️ em Barcelona';

  @override
  String get avatarChangeButton => 'Alterar foto';

  @override
  String get avatarRemoveButton => 'Remover foto';

  @override
  String get avatarUpdatedSuccess => 'Foto de perfil atualizada';

  @override
  String get avatarRemovedSuccess => 'Foto de perfil removida';

  @override
  String get avatarUploadError =>
      'Não foi possível atualizar a foto de perfil.';

  @override
  String get avatarTooLargeError =>
      'A imagem é muito grande (máx. 200 KB após compactação).';

  @override
  String get avatarInvalidTypeError =>
      'Formato de imagem não suportado. Use JPG, PNG ou WebP.';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get notificationDownloadingTitle => 'Baixando detalhes do título';

  @override
  String notificationFetchingData(int progress, int total) {
    return 'Obtendo dados dos títulos ($progress/$total)...';
  }

  @override
  String get notificationUpdatingProviders => 'Atualizando plataformas';

  @override
  String notificationCheckingAvailability(int progress, int total) {
    return 'Verificando disponibilidade ($progress/$total)...';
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
  String get selectLanguage => 'Selecionar idioma';

  @override
  String get messageEmptyLogin => 'Entrar no MovieScout';

  @override
  String get searchAiHint =>
      'Descreva o filme ou série que você está procurando...';

  @override
  String get searchBarHint => 'Filmes, séries, pessoas...';

  @override
  String get searchAiTooltip => 'Busca Inteligente (IA)';

  @override
  String get searchTitle => 'Pesquisar';

  @override
  String get searchPerson => 'Pesquisar por alguém';

  @override
  String get gallery => 'Galeria';

  @override
  String get searchProvider => 'Pesquisar uma plataforma';

  @override
  String get trailer => 'Trailer';

  @override
  String get includeGenres => 'Incluir';

  @override
  String get excludeGenres => 'Excluir';

  @override
  String get pressBackAgainToExit => 'Pressione voltar novamente para sair';

  @override
  String get back => 'Voltar';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get anonymousUser => 'Utilizador anónimo';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get login => 'Iniciar sessão';

  @override
  String get logout => 'Terminar sessão';

  @override
  String get loginSuccess => 'Sessão iniciada com sucesso.';

  @override
  String get loginFailed => 'Nome de usuário ou senha incorretos.';

  @override
  String get logoutSuccess => 'Sessão terminada com sucesso.';

  @override
  String get loginToTmdb => 'Iniciar sessão no TMDb';

  @override
  String get completeLoginToTmdb => 'Concluir processo de início de sessão';

  @override
  String get signInToWatchlist =>
      'É necessário ter sessão iniciada para adicionar títulos.';

  @override
  String get tvShow => 'Série';

  @override
  String get movie => 'Filme';

  @override
  String get select => 'Selecionar';

  @override
  String get imdbImport => 'Importação IMDb';

  @override
  String get imdbImportHint => 'Selecione um arquivo CSV exportado do IMDb';

  @override
  String get imdbImportWatchlist => 'Importar Watchlist';

  @override
  String get imdbImportRateslist => 'Importar avaliações';

  @override
  String get missingDescription => 'Sem descrição';

  @override
  String get flatrateProviders => 'Subscrição';

  @override
  String get rentProviders => 'Alugar';

  @override
  String get buyProviders => 'Comprar';

  @override
  String get freeProviders => 'Gratuito';

  @override
  String get adsProviders => 'Com anúncios';

  @override
  String get allTypes => 'Títulos';

  @override
  String get movies => 'Filmes';

  @override
  String get tvshows => 'Séries';

  @override
  String get miniseries => 'Minisséries';

  @override
  String get collection => 'Coleção';

  @override
  String get seeCollection => 'Ver coleção';

  @override
  String get sortAlphabetically => 'Alfabética';

  @override
  String get sortRating => 'Avaliação';

  @override
  String get sortUserRating => 'Minha avaliação';

  @override
  String get sortReleaseDate => 'Data de lançamento';

  @override
  String get sortRuntime => 'Duração';

  @override
  String get sortDateRated => 'Data da avaliação';

  @override
  String get sortRelevance => 'Relevância';

  @override
  String get sortAddedOrder => 'Data de adição';

  @override
  String get genres => 'Gêneros';

  @override
  String get titles => 'Títulos';

  @override
  String get rate_date => 'Data da avaliação';

  @override
  String get your_rate => 'Sua avaliação';

  @override
  String get reset_rate => 'Limpar avaliação';

  @override
  String get emptyRates => 'Você ainda não avaliou nenhum título.';

  @override
  String get seen => 'Visto';

  @override
  String get markAsSeen => 'Marcar como visto';

  @override
  String get ratedOnly => 'Avaliados';

  @override
  String get seenOnly => 'Vistos';

  @override
  String get followingOnly => 'Seguindo';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get rateslistTitle => 'Avaliados';

  @override
  String get yes => 'Sim';

  @override
  String get cancel => 'Cancelar';

  @override
  String get originaTitle => 'Título original';

  @override
  String get originalLanguage => 'Idioma original';

  @override
  String get originCountry => 'País';

  @override
  String get defaultScheme => 'Padrão';

  @override
  String get about => 'Sobre...';

  @override
  String get aboutDescription =>
      'O MovieScout é seu rastreador de filmes e séries desenvolvido com TMDb, OMDb & JustWatch.';

  @override
  String get aboutGithub => 'Visite o projeto no ';

  @override
  String get apiDisclaimer =>
      'Este produto usa a API do TMDb, mas não é endossado ou certificado pelo TMDb.';

  @override
  String get privacyDisclaimerPrefix => 'Leia a ';

  @override
  String get privacyDisclaimer => 'política de privacidade';

  @override
  String get recommended => 'Recomendados';

  @override
  String get providersTitle => 'Plataformas de streaming';

  @override
  String get providers => 'Plataformas';

  @override
  String get filterByProviders => 'Apenas disponíveis';

  @override
  String get noProvidersAvailable => 'Nenhuma plataforma disponível';

  @override
  String get discoverlistTitle => 'Descobrir';

  @override
  String get notReleasedYet => 'Ainda não lançado';

  @override
  String get unknownDuration => 'Duração não informada.';

  @override
  String get cast => 'Elenco';

  @override
  String get crew => 'Equipa técnica';

  @override
  String get seeThemAll => 'Ver todos';

  @override
  String get ratedCredits => 'Créditos avaliados';

  @override
  String get birthDate => 'Data de nascimento';

  @override
  String get deathDate => 'Data de falecimento';

  @override
  String get placeOfBirth => 'Local de nascimento';

  @override
  String get years => 'Anos';

  @override
  String get job => 'Cargo';

  @override
  String get department => 'Departamento';

  @override
  String get watchingNow => 'A ver agora';

  @override
  String get pinLimitReached => 'Você atingiu o limite de 5 títulos fixados.';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

  @override
  String get notificationTitle => 'Já disponível!';

  @override
  String notificationBody(Object title, Object provider) {
    return '$title já está disponível no $provider.';
  }

  @override
  String get notificationNewSeasonTitle => 'Nova temporada!';

  @override
  String notificationNewSeasonBody(Object title, Object provider) {
    return 'Nova temporada de $title disponível no $provider.';
  }

  @override
  String get selectRegion => 'Selecionar região';

  @override
  String get searchRegion => 'Pesquisar região';

  @override
  String get regionAuto => 'Detecção automática (IP)';

  @override
  String get shareLink => 'Partilhar';

  @override
  String get director => 'Diretor';

  @override
  String get creator => 'Criador';

  @override
  String get writer => 'Roteirista';

  @override
  String seasonsCount(Object count) {
    return '$count temps.';
  }

  @override
  String get notifications => 'Notificações';

  @override
  String get notificationsPermissionRequired =>
      'Deve permitir as notificações nas definições do sistema.';

  @override
  String get notificationsPermissionDescription =>
      'Para receber atualizações sobre disponibilidade de filmes e novas temporadas, ative as notificações nas definições.';

  @override
  String get openSettings => 'Abrir definições';

  @override
  String get settings => 'Definições';

  @override
  String get errorMessageGeneric =>
      'Ocorreu um erro. Tente novamente mais tarde.';

  @override
  String get notificationsHistory => 'Últimas notificações';

  @override
  String get notifyCompleteSeason => 'Notificar temporada completa';

  @override
  String get episodes => 'Episódios';

  @override
  String get selectSeason => 'Ver temporadas';

  @override
  String seasonLabel(Object count) {
    return 'Temporada $count';
  }

  @override
  String get notifyTitle => 'Notificar novas temporadas';

  @override
  String get notifyMessage =>
      'Deseja ser notificado quando uma nova temporada for lançada?';

  @override
  String get no => 'Não';

  @override
  String get none => 'Nenhum';

  @override
  String get results => 'Resultados';

  @override
  String inRoleContext(Object context) {
    return ' em $context';
  }

  @override
  String episodeLabel(Object count) {
    return 'Episódio $count';
  }

  @override
  String get edit => 'Editar';

  @override
  String get showEditContent => 'Mostrar botão de edição';

  @override
  String get translations => 'Traduções';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get close => 'Fechar';

  @override
  String get autoTranslation => 'Tradução automática';

  @override
  String get originalText => 'Texto original';

  @override
  String get addToHomeScreen => 'Adicionar ao ecrã principal';

  @override
  String get shortcutFailed => 'Falha ao adicionar atalho';

  @override
  String get rate => 'Avaliar';

  @override
  String get watchOn => 'Mais informações';

  @override
  String get status => 'Status';

  @override
  String get enableAiTranslation => 'IA';

  @override
  String get aiSettingsTitle => 'Inteligência Artificial';

  @override
  String get aiSettingsSubtitle =>
      'Pesquisa inteligente e funcionalidades de IA';

  @override
  String get aiProviderLabel => 'Fornecedor de IA';

  @override
  String get aiGoogleSettingsDescription =>
      'A IA permite encontrar filmes e séries através de descrições em linguagem natural. Para a utilizar sem custos, obtenha uma chave gratuita no Google AI Studio (sem necessidade de cartão).';

  @override
  String get aiGoogleGetApiKeyButton => 'Obter chave no Google AI Studio';

  @override
  String get aiGoogleApiKeyLabel => 'Chave de API do Google AI Studio';

  @override
  String get aiGoogleApiKeyHint => 'AIzaSy...';

  @override
  String get aiGoogleModelCustomHint => 'ex. gemini-3.1-flash-lite-preview';

  @override
  String get aiGoogleDeleteConfirmMessage =>
      'Tem a certeza de que pretende eliminar a chave de API do Google AI Studio deste dispositivo?';

  @override
  String get aiOpenRouterSettingsDescription =>
      'A IA permite encontrar filmes e séries através de descrições em linguagem natural. Obtenha uma chave gratuita no OpenRouter.';

  @override
  String get aiOpenRouterGetApiKeyButton => 'Obter chave no OpenRouter';

  @override
  String get aiOpenRouterApiKeyLabel => 'Chave de API OpenRouter';

  @override
  String get aiOpenRouterApiKeyHint => 'sk-or-v1-...';

  @override
  String get aiSaveKeyButton => 'Salvar chave';

  @override
  String get aiDeleteKeyButton => 'Eliminar';

  @override
  String get aiKeySaved => 'Chave de API salva com sucesso';

  @override
  String get aiKeyCleared => 'Chave de API eliminada';

  @override
  String get aiStatusNotConfigured => 'Chave de API não configurada';

  @override
  String get aiModelLabel => 'Modelo de IA';

  @override
  String get aiModelHelper =>
      'Selecione o modelo a utilizar para pesquisas e traduções. Os modelos gratuitos não consomem créditos.';

  @override
  String get aiThinkingLabel => 'Nível de raciocínio';

  @override
  String get aiThinkingHelper =>
      'Controla a profundidade de raciocínio do modelo. Níveis mais altos melhoram a qualidade, mas podem demorar mais.';

  @override
  String get aiThinkingLow => 'Baixo';

  @override
  String get aiThinkingMedium => 'Médio';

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
      'ex. meta-llama/llama-3.3-70b-instruct';

  @override
  String get delete => 'Eliminar';

  @override
  String get aiDeleteConfirmTitle => 'Eliminar chave de API';

  @override
  String get aiOpenRouterDeleteConfirmMessage =>
      'Tem a certeza de que pretende eliminar a chave de API? O OpenRouter não permite visualizá-la novamente após a criação.';

  @override
  String get searchTimeout =>
      'A busca demorou muito para responder. Tente novamente.';

  @override
  String get aiSearchTimeout =>
      'A busca com IA expirou. Tente uma descrição mais curta.';

  @override
  String get aiSearchError => 'Ocorreu um erro durante a busca com IA.';

  @override
  String get aiTranslationTimeout =>
      'A tradução com IA demorou demasiado tempo a responder. Tente novamente mais tarde ou mude de modelo.';

  @override
  String get aiTranslationError =>
      'Ocorreu um erro durante a tradução com IA. Tente novamente.';

  @override
  String aiRateLimitWithSeconds(int seconds) {
    return 'Limite da API atingido. Aguarde $seconds segundos antes de tentar novamente.';
  }

  @override
  String get aiRateLimitGeneric =>
      'Limite da API atingido. Aguarde um momento.';

  @override
  String get signInWithGoogle => 'Iniciar sessão com o Google';

  @override
  String get loginSubtitle =>
      'Inicie sessão para guardar e sincronizar as suas listas e avaliações.';

  @override
  String get googleSignInButton => 'Continuar com o Google';

  @override
  String get tmdbAccount => 'Conta do TMDb';

  @override
  String get tmdbImport => 'Importação TMDb';

  @override
  String get tmdbImportScreenTitle => 'Importação TMDb';

  @override
  String get tmdbImportScreenHeader => 'Importe seus dados do TMDb';

  @override
  String get tmdbImportScreenBody =>
      'Pode importar a sua watchlist e avaliações da sua conta TMDb. Inicie sessão no TMDb para continuar.';

  @override
  String get tmdbImportStartButton => 'Iniciar importação';

  @override
  String get tmdbImportSuccess => 'Dados importados com sucesso!';

  @override
  String get tmdbImportDownloadingWatchlist => 'Baixando watchlist...';

  @override
  String get tmdbImportDownloadingRateslist => 'Baixando avaliações...';

  @override
  String get tmdbImportDownloadingEpisodes => 'Baixando episódios avaliados...';

  @override
  String tmdbImportWatchlistCount(Object count) {
    return '$count títulos na watchlist';
  }

  @override
  String tmdbImportRateslistCount(Object count) {
    return '$count títulos avaliados';
  }

  @override
  String tmdbImportEpisodesCount(Object count) {
    return '$count episódios avaliados';
  }

  @override
  String get tmdbImportUploadTitle => 'Sincronizar com a conta';

  @override
  String get tmdbImportUploading => 'Enviando para sua conta...';

  @override
  String tmdbImportUploadedCount(Object count) {
    return '$count itens sincronizados com sua conta';
  }

  @override
  String get tmdbImportError => 'Erro ao importar dados';

  @override
  String get tmdbImportConsentText =>
      'A importação adicionará com segurança suas listas e notas do TMDb à sua conta do MovieScout.';

  @override
  String get loginConsentText =>
      'Ao iniciar sessão, concorda em guardar os seus dados nos servidores do MovieScout de acordo com os nossos ';

  @override
  String get termsOfService => 'termos de serviço';

  @override
  String get andThe => ' e a ';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar conta';

  @override
  String get deleteAccountConfirmMessage =>
      'Tem a certeza de que pretende eliminar a sua conta? Esta ação é irreversível.';

  @override
  String get deleteAccountSuccess => 'A sua conta foi eliminada com sucesso';

  @override
  String get deleteAccountError => 'Erro ao eliminar a conta';

  @override
  String get comments => 'Comentários';

  @override
  String get addComment => 'Adicionar comentário';

  @override
  String get editComment => 'Editar comentário';

  @override
  String get deleteComment => 'Eliminar comentário';

  @override
  String get writeComment => 'Escreva um comentário...';

  @override
  String get noCommentsYet => 'Ainda sem comentários';

  @override
  String get signInToComment =>
      'É necessário ter sessão iniciada para adicionar um comentário.';

  @override
  String get deleteCommentConfirm =>
      'Tem a certeza de que pretende eliminar o seu comentário?';

  @override
  String get save => 'Guardar';

  @override
  String get you => 'Tu';

  @override
  String get followingTab => 'A seguir';

  @override
  String get users => 'Utilizadores';

  @override
  String get user => 'Utilizador';

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'A seguir';

  @override
  String get unfollow => 'Deixar de seguir';

  @override
  String get latestRatedTitles => 'Últimos títulos avaliados';

  @override
  String get emptyFollowingList => 'Ainda não está a seguir nenhum utilizador.';

  @override
  String get emptyFollowingSearchHint =>
      'Pesquise utilizadores para segui-los e ver a sua atividade.';

  @override
  String get searchUsers => 'Pesquisar utilizadores';

  @override
  String get searchUsersPlaceholder => 'Pesquisar um utilizador...';

  @override
  String get noUsersFound => 'Nenhum utilizador encontrado';

  @override
  String get networkErrorMessage =>
      'Não foi possível ligar ao servidor. Verifique a sua ligação à internet.';

  @override
  String get publicProfileTitle => 'Perfil público';

  @override
  String get publicProfileSubtitle =>
      'Ative o seu perfil público para partilhar o que vê com a comunidade';

  @override
  String get privateProfileMessage => 'Este perfil é privado';

  @override
  String get enablePublicProfileBanner =>
      'Ative o seu perfil público para partilhar o que vê com a comunidade. Pode ser desativado nas definições.';

  @override
  String get enablePublicProfileButton => 'Ativar perfil público';

  @override
  String get noWatchingNowTitles => 'Não está a ver nenhum título no momento';

  @override
  String get noRatedTitles => 'Nenhum título avaliado';

  @override
  String get communityTabTitle => 'Separador da comunidade';

  @override
  String get communityTabSubtitle =>
      'Mostrar o separador da comunidade na barra de navegação';

  @override
  String get emptyFollowingCommunityHint =>
      'Pode ocultar este separador nas definições se não o usar.';

  @override
  String get shareAppCommunityPrompt =>
      'Partilhe o MovieScout com os seus conhecidos e comece a criar a sua comunidade.';

  @override
  String get shareAppButton => 'Partilhar MovieScout';

  @override
  String get shareAppMessage =>
      'Junte-se ao MovieScout para descobrir e partilhar filmes e séries!';

  @override
  String get shareAppGooglePlay => 'Instale no Google Play:';

  @override
  String get settingsSectionPreferences => 'Preferências de conteúdo';

  @override
  String get settingsSectionNotifications => 'Notificações';

  @override
  String get settingsSectionCommunity => 'Comunidade e perfil';

  @override
  String get settingsSectionTools => 'Ferramentas e funcionalidades';

  @override
  String get settingsSectionData => 'Dados e importação';

  @override
  String get settingsNotificationsEnabledSubtitle =>
      'Alertas de disponibilidade ativos';

  @override
  String get settingsNotificationsDisabledSubtitle =>
      'Alertas de disponibilidade desativados';

  @override
  String get settingsNotifySeasonComplete =>
      'Notifica quando a temporada está completa';

  @override
  String get settingsNotifySeasonFirstEp =>
      'Notifica apenas na estreia do primeiro episódio';

  @override
  String settingsProvidersCount(Object count) {
    return '$count plataformas selecionadas';
  }

  @override
  String get settingsProvidersNone => 'Nenhuma plataforma selecionada';

  @override
  String get settingsAiConfigured => 'Chave de API configurada';

  @override
  String get settingsAiNotConfigured => 'Nenhuma chave configurada';

  @override
  String get settingsProfilePublic => 'Visível para a comunidade';

  @override
  String get settingsProfilePrivate => 'Perfil privado';

  @override
  String get settingsCommunityVisible => 'Visível na barra de navegação';

  @override
  String get settingsCommunityHidden => 'Oculta';

  @override
  String get settingsEditVisible => 'Visíveis nas fichas';

  @override
  String get settingsEditHidden => 'Ocultos';

  @override
  String get settingsImdbSubtitle =>
      'Ficheiro CSV (lista de acompanhamento e avaliações)';

  @override
  String get settingsTmdbSubtitle => 'Lista de acompanhamento e avaliações';

  @override
  String get settingsDeleteAccountSubtitle => 'Ação irreversível';

  @override
  String get understood => 'Entendido';

  @override
  String get settingsInfoProvidersTitle => 'Plataformas de streaming';

  @override
  String get settingsInfoProvidersIntro =>
      'Como o MovieScout utiliza as suas plataformas?';

  @override
  String get settingsInfoProvidersItem1Title => 'Alertas de disponibilidade';

  @override
  String get settingsInfoProvidersItem1Desc =>
      'O MovieScout atualiza periodicamente cada título da sua lista a partir do TMDb (com dados de disponibilidade do JustWatch). Se for exibido numa das plataformas selecionadas aqui, recebe uma notificação.';

  @override
  String get settingsInfoProvidersItem2Title => 'Filtro em pesquisas';

  @override
  String get settingsInfoProvidersItem2Desc =>
      'Filtre rapidamente o catálogo para ver apenas o conteúdo disponível nas suas subscrições ativas.';

  @override
  String get settingsInfoProvidersItem3Title => 'Catálogo regional';

  @override
  String get settingsInfoProvidersItem3Desc =>
      'A disponibilidade adapta-se automaticamente ao país selecionado nas definições.';

  @override
  String get settingsInfoNotificationsTitle =>
      'Como funcionam as notificações?';

  @override
  String get settingsInfoNotificationsIntro =>
      'Alertas automáticos de disponibilidade';

  @override
  String get settingsInfoNotificationsItem1Title => 'Lançamentos na lista';

  @override
  String get settingsInfoNotificationsItem1Desc =>
      'Receba um alerta quando um título da sua lista estiver disponível nas suas plataformas selecionadas.';

  @override
  String get settingsInfoNotificationsItem2Title =>
      'Novas temporadas de séries';

  @override
  String get settingsInfoNotificationsItem2Desc =>
      'Por predefinição, avisamos na estreia do primeiro episódio. Se ativar \'Temporada completa\', o alerta aguarda a transmissão de todos os episódios.';

  @override
  String get settingsInfoNotificationsItem3Title =>
      'Verificações em segundo plano';

  @override
  String get settingsInfoNotificationsItem3Desc =>
      'O MovieScout verifica novidades periodicamente de forma silenciosa e sem gastar bateria.';

  @override
  String get settingsInfoAiTitle => 'Inteligência Artificial';

  @override
  String get settingsInfoAiIntro =>
      'Melhorias na pesquisa e tradução de títulos';

  @override
  String get settingsInfoAiItem1Title => 'Traduções contextuais';

  @override
  String get settingsInfoAiItem1Desc =>
      'Gera traduções naturais para sinopses e títulos adaptadas ao tom cinematográfico quando não estão disponíveis no seu idioma.';

  @override
  String get settingsInfoAiItem2Title => 'Pesquisa inteligente';

  @override
  String get settingsInfoAiItem2Desc =>
      'Encontre filmes descrevendo cenas, enredos ou personagens mesmo sem se lembrar do título.';

  @override
  String get settingsInfoAiItem3Title => 'Chave privada e segura';

  @override
  String get settingsInfoAiItem3Desc =>
      'A sua chave de API é armazenada de forma segura e privada apenas no seu dispositivo.';

  @override
  String get settingsInfoAiNote =>
      'Importante: Os modelos gratuitos de IA podem ter tempos de resposta mais lentos ou limites temporários de pedidos.';

  @override
  String get settingsInfoProfileTitle => 'Perfil Público e Comunidade';

  @override
  String get settingsInfoProfileIntro => 'A dimensão social do MovieScout';

  @override
  String get settingsInfoProfileItem1Title => 'Partilhe a sua atividade';

  @override
  String get settingsInfoProfileItem1Desc =>
      'Permite que outros utilizadores encontrem o seu perfil, o sigam e vejam o que está a ver e as suas avaliações.';

  @override
  String get settingsInfoProfileItem2Title => 'Privacidade sob controlo';

  @override
  String get settingsInfoProfileItem2Desc =>
      'Alterne para o modo privado a qualquer momento. Apenas títulos e avaliações públicas são partilhados, nunca dados pessoais.';

  @override
  String get settingsInfoProfileItem3Title => 'Separador da comunidade';

  @override
  String get settingsInfoProfileItem3Desc =>
      'Mostre ou oculte o separador da comunidade na barra de navegação inferior de acordo com a sua preferência.';

  @override
  String get settingsInfoEditTitle => 'Colaboração e edição no TMDb';

  @override
  String get settingsInfoEditIntro =>
      'Ajude a expandir a base de dados aberta e a melhorar as informações.';

  @override
  String get settingsInfoEditItem1Title =>
      'Acesso direto a partir dos detalhes';

  @override
  String get settingsInfoEditItem1Desc =>
      'Mostra um ícone de lápis nas páginas de filmes e séries para aceder diretamente à edição no TMDb.';

  @override
  String get settingsInfoEditItem2Title => 'Comunidade e dados abertos';

  @override
  String get settingsInfoEditItem2Desc =>
      'Todas as informações do MovieScout vêm do The Movie Database (TMDb), um projeto colaborativo da comunidade.';

  @override
  String get settingsInfoEditItem3Title => 'Melhoria de conteúdos e traduções';

  @override
  String get settingsInfoEditItem3Desc =>
      'Pode adicionar ou corrigir títulos, sinopses e detalhes em qualquer idioma para benefício de todos.';

  @override
  String get settingsInfoEditNote =>
      'Para editar conteúdo no TMDb, só precisa de iniciar sessão com uma conta gratuita em themoviedb.org.';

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
  String get discoveryDurationShort => 'Filmes curtos (40 - 90 min)';

  @override
  String get discoveryDurationStandard => 'Standard (90 - 120 min)';

  @override
  String get discoveryDurationEpic => 'Epic (> 120 min)';

  @override
  String get discoveryDurationShortFilm => 'Curtas-metragens (< 40 min)';

  @override
  String get discoveryFilterByYourProviders =>
      'Apenas disponíveis nas suas plataformas';

  @override
  String get noProvidersSelectedPrompt =>
      'Seleciona as tuas plataformas para ver apenas títulos disponíveis agora.';

  @override
  String get emptyWatchlistTitle => 'A sua lista está vazia';

  @override
  String get emptyWatchlistMessage =>
      'Guarde os filmes e séries que deseja ver mais tarde.';

  @override
  String get emptyWatchlistGuestMessage =>
      'Inicie sessão para guardar a sua lista e sincronizá-la em todos os seus dispositivos.';

  @override
  String get emptySearchTitle => 'Sem resultados';

  @override
  String get emptySearchMessage =>
      'Nenhum título ou pessoa encontrado. Verifique a ortografia ou tente outras palavras-chave.';

  @override
  String get emptyDiscoveryTitle => 'Nenhum título encontrado';

  @override
  String get emptyDiscoveryMessage =>
      'Nenhum título corresponde a todos os filtros selecionados. Tente ajustar ou remover alguns filtros.';

  @override
  String get emptyRatesMessage =>
      'Classifique os filmes e séries que já viu para recordar a sua opinião e receber melhores recomendações.';

  @override
  String get emptyFollowingGuestTitle => 'Ligue-se à comunidade';

  @override
  String get emptyFollowingGuestMessage =>
      'Inicie sessão para seguir outros utilizadores, descobrir o que estão a ver e partilhar avaliações.';

  @override
  String get existingTranslation => 'Tradução existente';

  @override
  String otherTranslations(Object count) {
    return 'Outras traduções ($count)';
  }

  @override
  String aiPromptMissingLanguage(Object language) {
    return 'Ainda não existe um prompt otimizado para $language (será usado o inglês).';
  }

  @override
  String get aiPromptRequestButton => 'Pedir';

  @override
  String aiPromptRequestSubject(Object language, Object code) {
    return '[MovieScout] Pedido de prompt IA: $language ($code)';
  }

  @override
  String aiPromptRequestBody(Object language, Object code) {
    return 'Olá,\n\nGostaria de pedir um prompt de tradução por IA otimizado para $language ($code).\n\nSe for útil, também me ofereço para colaborar na redação ou revisão do prompt neste idioma.';
  }

  @override
  String get applyTranslationToTmdb => 'Abrir no TMDb e preencher';

  @override
  String get tmdbEditPageTitle => 'Editar no TMDb';

  @override
  String get tmdbInjectTranslation => 'Preencher campos';

  @override
  String get tmdbEditLoginRequired =>
      'Inicia sessão no TMDb; os campos serão preenchidos automaticamente quando a página de edição carregar.';

  @override
  String get tmdbTranslationInjected =>
      'Campos preenchidos com a tradução. Revê e guarda as alterações no TMDb.';

  @override
  String get tmdbFieldsNotFound =>
      'Campos de edição não detetados aqui. Abre os campos de tradução e toca em Preencher campos.';

  @override
  String get sessionExpiredMessage =>
      'A tua sessão foi encerrada inesperadamente. Por favor, inicia sessão novamente.';

  @override
  String get tmdbSaveTranslation => 'Guardar no TMDb';

  @override
  String get tmdbSaveButtonNotFound =>
      'Botão de guardar não encontrado nesta página.';

  @override
  String get emptyNotificationsTitle => 'Sem notificações';

  @override
  String get emptyNotificationsMessage =>
      'Verá alertas aqui quando títulos da sua lista ficarem disponíveis ou estrear uma nova temporada.';

  @override
  String get emptyRegionsFound => 'Nenhuma região encontrada';

  @override
  String get emptyTranslationsTitle => 'Sem traduções';

  @override
  String get emptyTranslationsMessage =>
      'Não foi encontrada nenhuma tradução registada para este título.';

  @override
  String get emptyCreditsTitle => 'Sem créditos';

  @override
  String get emptyCreditsMessage =>
      'Não foram encontrados filmes ou séries para esta pessoa nesta secção.';

  @override
  String get emptyPeopleFound => 'Nenhuma pessoa encontrada';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get publicCommentTitle => 'Comentário público';

  @override
  String get privateCommentTitle => 'Comentário privado';

  @override
  String get publicCommentSubtitle => 'Visível para todos';

  @override
  String get privateCommentSubtitle => 'Visível apenas para si';

  @override
  String get publicCommentBadge => 'Público';

  @override
  String get privateCommentBadge => 'Privado';

  @override
  String get discardChangesTitle => 'Descartar alterações?';

  @override
  String get discardChangesMessage =>
      'Tem alterações por guardar. Se sair agora, serão perdidas.';

  @override
  String get discard => 'Descartar';

  @override
  String get makeCommentPublic => 'Tornar público';

  @override
  String get makeCommentPrivate => 'Tornar privado';

  @override
  String get loginOrDivider => 'ou';

  @override
  String get emailAddressLabel => 'E-mail';

  @override
  String get emailAddressHint => 'nome@exemplo.com';

  @override
  String get emailInvalidError => 'Introduza um e-mail válido.';

  @override
  String get otpSendCodeButton => 'Receber código por e-mail';

  @override
  String get otpCodeLabel => 'Código de verificação';

  @override
  String otpCodeSentMessage(Object email) {
    return 'Enviámos um código de 8 dígitos para $email.';
  }

  @override
  String get otpVerifyButton => 'Verificar e iniciar sessão';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String otpResendCooldown(Object seconds) {
    return 'Reenviar em $seconds s';
  }

  @override
  String get otpChangeEmailButton => 'Alterar e-mail';

  @override
  String get otpInvalidCodeError => 'O código é inválido ou expirou.';

  @override
  String get otpSendFailedError =>
      'Não foi possível enviar o código. Tente novamente mais tarde.';

  @override
  String get otpRateLimitError =>
      'Demasiadas tentativas. Aguarde um momento antes de tentar novamente.';

  @override
  String get editUsernameTitle => 'Nome de utilizador';

  @override
  String get editUsernameHint => 'Como os outros utilizadores o verão';

  @override
  String get usernameInvalidError =>
      'Introduza um nome de utilizador válido (máx. 50 caracteres).';

  @override
  String get usernameUpdatedSuccess => 'Nome de utilizador atualizado';

  @override
  String get usernameNotSet => 'Não definido';

  @override
  String otpEmailSubject(Object code) {
    return 'O seu código de acesso ao MovieScout: $code';
  }

  @override
  String get otpEmailHeading => 'Código de verificação';

  @override
  String get otpEmailIntro =>
      'Introduza este código de 8 dígitos no MovieScout para iniciar sessão:';

  @override
  String get otpEmailExpiry =>
      'Este código irá expirar em breve. Se não solicitou este e-mail, pode ignorá-lo.';

  @override
  String get otpEmailFooter => 'A equipa do MovieScout';

  @override
  String get otpEmailMadeIn => 'Feito com ❤️ a partir de Barcelona';

  @override
  String get avatarChangeButton => 'Alterar foto';

  @override
  String get avatarRemoveButton => 'Remover foto';

  @override
  String get avatarUpdatedSuccess => 'Foto de perfil atualizada';

  @override
  String get avatarRemovedSuccess => 'Foto de perfil removida';

  @override
  String get avatarUploadError =>
      'Não foi possível atualizar a foto de perfil.';

  @override
  String get avatarTooLargeError =>
      'A imagem é demasiado grande (máx. 200 KB após compressão).';

  @override
  String get avatarInvalidTypeError =>
      'Formato de imagem não suportado. Utilize JPG, PNG ou WebP.';
}
