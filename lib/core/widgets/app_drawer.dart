import 'package:moviescout/core/services/app_service.dart';
import 'package:moviescout/core/utils/url_constants.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:moviescout/core/navigation/app_navigator.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/features/settings/widgets/username_dialog.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:moviescout/core/widgets/app_poster_image.dart';
import 'package:moviescout/core/utils/app_constants.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = Provider.of<SupabaseAuthService>(context).isLoggedIn;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          _userProfileTile(context),
          _settingsTile(context),
          if (isLoggedIn) _notificationsHistoryTile(context),
          _aboutTile(context),
          const Divider(),
          _userSessionTile(context, isLoggedIn),
        ],
      ),
    );
  }

  Widget _settingsTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.settings),
      title: Text(AppLocalizations.of(context)!.settings),
      onTap: () {
        Navigator.of(context).pop();
        context.toSettings();
      },
    );
  }

  Widget _notificationsHistoryTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.history),
      title: Text(AppLocalizations.of(context)!.notificationsHistory),
      onTap: () {
        Navigator.of(context).pop();
        context.toNotifications();
      },
    );
  }

  Widget _userProfileTile(BuildContext context) {
    var supabaseAuth = Provider.of<SupabaseAuthService>(context);

    String? avatarUrl;
    String? userName;

    if (supabaseAuth.isLoggedIn) {
      final profile = supabaseAuth.userProfile;
      final metadata = supabaseAuth.currentUser?.userMetadata;

      final profileAvatar = profile?['avatar_url'] as String?;
      final metadataAvatar =
          (metadata?['avatar_url'] ?? metadata?['picture']) as String?;
      avatarUrl = (profileAvatar != null && profileAvatar.isNotEmpty)
          ? profileAvatar
          : metadataAvatar;

      final profileUsername = (profile?['username'] as String?)?.trim();
      final metadataName =
          ((metadata?['full_name'] ?? metadata?['name']) as String?)?.trim();
      final email = supabaseAuth.currentUser?.email?.trim() ?? '';
      final emailLocalPart =
          email.contains('@') ? email.split('@').first.trim() : '';

      if (profileUsername != null && profileUsername.isNotEmpty) {
        userName = profileUsername;
      } else if (metadataName != null && metadataName.isNotEmpty) {
        userName = metadataName;
      } else if (emailLocalPart.isNotEmpty) {
        userName = emailLocalPart;
      }
    }

    userName ??= AppLocalizations.of(context)!.anonymousUser;

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isLoggedIn = supabaseAuth.isLoggedIn;

    return DrawerHeader(
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: isLoggedIn
            ? () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                final updated = await UsernameDialog.show(
                  navigator.context,
                  initialUsername: supabaseAuth.username,
                );
                if (updated) {
                  SnackMessage.showSnackBar(l10n.usernameUpdatedSuccess);
                }
              }
            : null,
        child: Padding(
          padding: AppSpacing.edgeInsetsAllLg,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: Colors.transparent,
                child: ClipOval(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: AppPosterImage(
                      imageUrl: avatarUrl,
                      fallbackType: PosterFallbackType.account,
                      aspectRatio: 1.0,
                      memCacheWidth: 80,
                      memCacheHeight: 80,
                      fit: BoxFit.cover,
                      fallbackFit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      userName,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (isLoggedIn) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutTile(BuildContext context) {
    return AboutListTile(
      icon: Icon(Icons.info),
      applicationName: 'MovieScout',
      applicationVersion: dotenv.env['VERSION'] ?? 'x.x.x',
      applicationIcon: SizedBox(
        width: 48,
        height: 48,
        child: Image.asset('assets/logo-icon.png'),
      ),
      aboutBoxChildren: [
        Text(AppLocalizations.of(context)!.aboutDescription),
        const SizedBox(height: 8),
        SelectableText.rich(
          TextSpan(
            children: [
              TextSpan(text: AppLocalizations.of(context)!.aboutGithub),
              TextSpan(
                text: 'github',
                style: const TextStyle(
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap =
                      () => launchUrl(Uri.parse(UrlConstants.githubRepoUrl)),
              ),
            ],
          ),
        ),
        SelectableText.rich(
          TextSpan(
            children: [
              TextSpan(
                  text: AppLocalizations.of(context)!.privacyDisclaimerPrefix),
              TextSpan(
                text: AppLocalizations.of(context)!.privacyDisclaimer,
                style: const TextStyle(
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap =
                      () => launchUrl(Uri.parse(UrlConstants.privacyPolicyUrl)),
              ),
              const TextSpan(text: ' • '),
              TextSpan(
                text: AppLocalizations.of(context)!.termsOfService,
                style: const TextStyle(
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () =>
                      launchUrl(Uri.parse(UrlConstants.termsOfServiceUrl)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text(
          AppLocalizations.of(context)!.apiDisclaimer,
          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 16),
        if (kDebugMode || dotenv.env[AppConstants.enableLogs] == 'true')
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop(); // Close About dialog
                  Navigator.pop(context); // Close Drawer
                  context.toLogs();
                },
                icon: const Icon(Icons.history),
                label: const Text('App logs'),
              ),
            ],
          ),
      ],
      child: Text(AppLocalizations.of(context)!.about),
    );
  }

  Widget _userSessionTile(BuildContext context, bool isUserLoggedIn) {
    return ListTile(
      leading: Icon(isUserLoggedIn ? Icons.logout : Icons.login),
      title: Text(isUserLoggedIn
          ? AppLocalizations.of(context)!.logout
          : AppLocalizations.of(context)!.login),
      onTap: () {
        Navigator.of(context).pop();
        if (isUserLoggedIn) {
          _logout(context);
        } else {
          context.toLogin();
        }
      },
    );
  }

  void _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final logoutSuccessText = AppLocalizations.of(context)!.logoutSuccess;

    await SupabaseAuthService().signOut();
    await AppService().clearUserData();

    SnackMessage.showSnackBar(logoutSuccessText);
    navigator.popUntil((route) => route.isFirst);
  }
}
