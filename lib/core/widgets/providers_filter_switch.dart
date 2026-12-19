import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/navigation/app_navigator.dart';
import 'package:moviescout/core/theme/app_dimensions.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/core/theme/title_list_theme.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/features/settings/services/tmdb_provider_service.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class ProvidersFilterSwitch extends StatelessWidget {
  final bool hasProviders;
  final bool isFilterEnabled;
  final ValueChanged<bool> onChanged;
  final ValueChanged<List<int>> onProvidersConfigured;

  const ProvidersFilterSwitch({
    super.key,
    required this.hasProviders,
    required this.isFilterEnabled,
    required this.onChanged,
    required this.onProvidersConfigured,
  });

  void _promptConfigureProviders(BuildContext context, AppLocalizations l10n) {
    SnackMessage.showActionSnackBar(
      message: l10n.noProvidersSelectedPrompt,
      actionLabel: l10n.settings,
      onAction: () async {
        if (!context.mounted) return;
        final providerService =
            Provider.of<TmdbProviderService>(context, listen: false);
        await context.toProviders();
        if (!context.mounted) return;
        final providerIds = providerService.enabledProviderIds;
        if (providerIds.isNotEmpty) {
          onProvidersConfigured(providerIds);
        }
      },
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleTheme = Theme.of(context).extension<TitleListTheme>()!;
    final l10n = AppLocalizations.of(context)!;
    final isActive = hasProviders && isFilterEnabled;
    final activeColor = titleTheme.controlPanelActiveFilterBackground;
    final inactiveColor = titleTheme.controlPanelInactiveFilterForeground;

    return Tooltip(
      message: l10n.discoveryFilterByYourProviders,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: AppSpacing.edgeInsetsAllZero,
            constraints: const BoxConstraints(
              minWidth: AppDimensions.compactIconButtonSize,
              minHeight: AppDimensions.compactIconButtonSize,
            ),
            icon: Icon(
              Icons.tv,
              size: AppDimensions.controlPanelIconSize,
              color: isActive ? activeColor : inactiveColor,
            ),
            onPressed: () {
              if (!hasProviders) {
                _promptConfigureProviders(context, l10n);
                return;
              }
              onChanged(!isActive);
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          Switch(
            value: isActive,
            onChanged: (bool value) {
              if (!hasProviders) {
                _promptConfigureProviders(context, l10n);
                return;
              }
              onChanged(value);
            },
          ),
        ],
      ),
    );
  }
}
