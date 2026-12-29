import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_breakpoints.dart';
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

  // Uses a fullscreen route instead of showDialog so the opaque surface avoids
  // translucent backdrop lag during keyboard animations.
  static Future<bool> show(
    BuildContext context, {
    required String initialUsername,
  }) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => UsernameDialog(initialUsername: initialUsername),
      ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.editUsernameTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilledButton(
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
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.edgeInsetsAllLg,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: TextField(
                controller: _controller,
                enabled: !_isSaving,
                autofocus: true,
                maxLength: 50,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: loc.editUsernameTitle,
                  hintText: loc.editUsernameHint,
                  errorText: _errorMessage,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  border: const OutlineInputBorder(
                    borderRadius: AppRadius.borderSm,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
