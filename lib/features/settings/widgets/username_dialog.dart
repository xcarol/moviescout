import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_dimensions.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class UsernameDialog extends StatefulWidget {
  final String initialUsername;

  const UsernameDialog({
    super.key,
    required this.initialUsername,
  });

  static Future<bool> show(
    BuildContext context, {
    required String initialUsername,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => UsernameDialog(initialUsername: initialUsername),
    );
    return result ?? false;
  }

  @override
  State<UsernameDialog> createState() => _UsernameDialogState();
}

class _UsernameDialogState extends State<UsernameDialog> {
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final loc = AppLocalizations.of(context)!;
    final trimmed = _controller.text.trim();
    if (!SupabaseAuthService.isValidUsername(trimmed)) {
      setState(() => _errorMessage = loc.usernameInvalidError);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final authService =
        Provider.of<SupabaseAuthService>(context, listen: false);
    final ok = await authService.updateUsername(trimmed);

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = loc.errorMessageGeneric;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.dialog),
      title: Text(loc.editUsernameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            enabled: !_isSaving,
            autofocus: true,
            maxLength: 50,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_errorMessage != null) setState(() => _errorMessage = null);
            },
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: loc.editUsernameHint,
              errorText: _errorMessage,
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest,
              border: const OutlineInputBorder(
                borderRadius: AppRadius.borderSm,
              ),
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      actions: [
        FilledButton.tonal(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(loc.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? SizedBox(
                  width: AppDimensions.buttonInlineIconSize,
                  height: AppDimensions.buttonInlineIconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: AppDimensions.buttonProgressStrokeWidth,
                    color: theme.colorScheme.onPrimary,
                  ),
                )
              : Text(loc.save),
        ),
      ],
    );
  }
}
