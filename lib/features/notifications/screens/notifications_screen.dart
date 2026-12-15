import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/widgets/app_poster_image.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/main.dart';
import 'package:moviescout/core/theme/custom_colors.dart';
import 'package:moviescout/core/theme/app_breakpoints.dart';
import 'package:moviescout/core/widgets/app_empty_state.dart';
import 'package:moviescout/features/notifications/models/saved_notification.dart';
import 'package:moviescout/core/navigation/deep_link_service.dart';
import 'package:moviescout/features/settings/services/preferences_service.dart';
import 'package:moviescout/core/utils/app_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:moviescout/features/settings/services/tmdb_provider_service.dart';
import 'package:moviescout/features/settings/models/tmdb_provider.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with WidgetsBindingObserver, RouteAware {
  List<SavedNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotifications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadNotifications();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    await PreferencesService().refresh();
    final prefs = PreferencesService().prefs;
    final listStr = prefs.getStringList(AppConstants.savedNotifications) ?? [];
    if (mounted) {
      setState(() {
        _notifications =
            listStr.map((e) => SavedNotification.fromJson(e)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final providerService = Provider.of<TmdbProviderService>(context);
    final colors = Theme.of(context).colorScheme;
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final allProviders = providerService.providers;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.notificationsHistory),
      ),
      body: _notifications.isEmpty
          ? Center(
              child: AppEmptyState(
                imageAsset: 'assets/empty-notifications.png',
                title: localizations.emptyNotificationsTitle,
                message: localizations.emptyNotificationsMessage,
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notification = _notifications[index];

                    return Column(
                      children: [
                        if (index == 0)
                          Divider(
                            height: 1,
                            color: customColors.dividerColor,
                          ),
                        ListTile(
                          leading: SizedBox(
                            width: 50,
                            height: 75,
                            child: AppPosterImage(
                              imageUrl: notification.imageUrl,
                              fallbackType: PosterFallbackType.tvShow,
                              aspectRatio: 2 / 3,
                              borderRadius: AppRadius.borderXs,
                              memCacheWidth: 100,
                              memCacheHeight: 150,
                            ),
                          ),
                          title: Text(notification.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat.yMMMd(Localizations.localeOf(context)
                                        .toString())
                                    .format(notification.timestamp.toLocal()),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              if (notification.providerIds.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  children: notification.providerIds.map((id) {
                                    final providerData = allProviders[id];
                                    if (providerData == null) {
                                      return const SizedBox.shrink();
                                    }
                                    return _providerLogo(providerData);
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                          onTap: notification.payload != null
                              ? () {
                                  final parts =
                                      notification.payload!.split('|');
                                  if (parts.length == 2) {
                                    final type = parts[0];
                                    final id = int.tryParse(parts[1]);
                                    if (id != null) {
                                      DeepLinkService().navigateTo(type, id);
                                    }
                                  }
                                }
                              : null,
                        ),
                        Divider(
                          height: 1,
                          color: Theme.of(context)
                              .extension<CustomColors>()!
                              .dividerColor,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }

  Widget _providerLogo(Map<String, String> providerData) {
    final provider = TmdbProvider(provider: providerData);
    final logoPath = provider.logoPath;
    final name = provider.name;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Tooltip(
        message: name,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.0),
          child: CachedNetworkImage(
            imageUrl: logoPath,
            width: 24,
            height: 24,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => Image.asset(
              'assets/provider-placeholder.png',
              width: 24,
              height: 24,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
