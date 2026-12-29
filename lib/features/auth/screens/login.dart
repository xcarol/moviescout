import 'dart:async';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/services/error_service.dart';
import 'package:moviescout/core/theme/app_dimensions.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/core/theme/custom_colors.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/core/utils/url_constants.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/features/settings/services/language_service.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  static const int _otpLength = 8;
  static const int _resendCooldownSeconds = 60;
  static const double _formMaxWidth = 380.0;
  static const double _otpLetterSpacing = 6.0;
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _isLoadingGoogle = false;
  bool _isLoadingOtp = false;
  bool _isOtpStep = false;
  String? _errorMessage;
  String _sentEmail = '';
  int _resendCountdown = 0;
  Timer? _cooldownTimer;
  String _lastAutoSubmittedCode = '';

  bool get _isBusy => _isLoadingGoogle || _isLoadingOtp;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _resendCountdown = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown <= 1) {
        timer.cancel();
        setState(() => _resendCountdown = 0);
      } else {
        setState(() => _resendCountdown--);
      }
    });
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    final loc = AppLocalizations.of(context)!;
    final email = isResend ? _sentEmail : _emailController.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      setState(() => _errorMessage = loc.emailInvalidError);
      return;
    }

    setState(() {
      _isLoadingOtp = true;
      _errorMessage = null;
    });

    final authService =
        Provider.of<SupabaseAuthService>(context, listen: false);
    final result = await authService.sendEmailOtp(
      email,
      locale: LanguageService().currentLanguage,
    );

    if (!mounted) return;
    setState(() => _isLoadingOtp = false);

    switch (result) {
      case OtpAuthResult.success:
        setState(() {
          _sentEmail = email;
          _isOtpStep = true;
          _otpController.clear();
          _lastAutoSubmittedCode = '';
        });
        _startResendCooldown();
      case OtpAuthResult.rateLimited:
        setState(() => _errorMessage = loc.otpRateLimitError);
      case OtpAuthResult.invalidCode:
      case OtpAuthResult.error:
        setState(() => _errorMessage = loc.otpSendFailedError);
    }
  }

  Future<void> _verifyOtp() async {
    final loc = AppLocalizations.of(context)!;
    final code = _otpController.text.trim();
    if (code.length != _otpLength || _isBusy) return;

    _lastAutoSubmittedCode = code;
    setState(() {
      _isLoadingOtp = true;
      _errorMessage = null;
    });

    final authService =
        Provider.of<SupabaseAuthService>(context, listen: false);
    final result = await authService.verifyEmailOtp(_sentEmail, code);

    if (!mounted) return;
    setState(() => _isLoadingOtp = false);

    switch (result) {
      case OtpAuthResult.success:
        SnackMessage.showSnackBar(loc.loginSuccess);
        Navigator.pop(context);
      case OtpAuthResult.rateLimited:
        setState(() => _errorMessage = loc.otpRateLimitError);
      case OtpAuthResult.invalidCode:
        setState(() => _errorMessage = loc.otpInvalidCodeError);
      case OtpAuthResult.error:
        setState(() => _errorMessage = loc.errorMessageGeneric);
    }
  }

  void _onOtpChanged(String value) {
    final digits = value.trim();
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
    if (digits.length < _otpLength) {
      _lastAutoSubmittedCode = '';
      setState(() {});
      return;
    }
    setState(() {});
    if (digits.length == _otpLength &&
        digits != _lastAutoSubmittedCode &&
        !_isBusy) {
      _verifyOtp();
    }
  }

  void _changeEmail() {
    _cooldownTimer?.cancel();
    setState(() {
      _isOtpStep = false;
      _errorMessage = null;
      _otpController.clear();
      _resendCountdown = 0;
      _lastAutoSubmittedCode = '';
    });
  }

  Future<void> _loginWithGoogle() async {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
      SnackMessage.showSnackBar('Platform not supported');
      return;
    }

    setState(() {
      _isLoadingGoogle = true;
      _errorMessage = null;
    });
    final authService =
        Provider.of<SupabaseAuthService>(context, listen: false);
    final success = await authService.signInWithGoogle();

    if (mounted) {
      setState(() => _isLoadingGoogle = false);
      if (success) {
        SnackMessage.showSnackBar(AppLocalizations.of(context)!.loginSuccess);
        Navigator.pop(context);
      } else {
        ErrorService.log(
          'Failed to sign in with Google',
          userMessage: AppLocalizations.of(context)!.loginFailed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.loginTitle),
      ),
      body: Center(child: loginBody(context)),
    );
  }

  Widget loginBody(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final customColors = theme.extension<CustomColors>();
    final isLoggedIn = Provider.of<SupabaseAuthService>(context).isLoggedIn;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _formMaxWidth),
          child: Padding(
            padding: AppSpacing.edgeInsetsAllXl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isLoggedIn) ...[
                  if (_isOtpStep)
                    ..._buildOtpStep(loc, theme)
                  else
                    ..._buildEmailAndGoogleStep(loc, theme, customColors),
                  const SizedBox(height: AppSpacing.xl),
                  Padding(
                    padding: AppSpacing.edgeInsetsHLg,
                    child: SelectableText.rich(
                      TextSpan(
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        children: [
                          TextSpan(text: loc.loginConsentText),
                          TextSpan(
                            text: loc.privacyDisclaimer,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => launchUrl(
                                    Uri.parse(UrlConstants.privacyPolicyUrl),
                                  ),
                          ),
                          TextSpan(text: loc.andThe),
                          TextSpan(
                            text: loc.termsOfService,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => launchUrl(
                                    Uri.parse(UrlConstants.termsOfServiceUrl),
                                  ),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildEmailAndGoogleStep(
    AppLocalizations loc,
    ThemeData theme,
    CustomColors? customColors,
  ) {
    return [
      Text(
        loc.loginSubtitle,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.xl),
      if (_errorMessage != null) ...[
        _buildErrorBanner(theme, _errorMessage!),
        const SizedBox(height: AppSpacing.md),
      ],
      TextField(
        controller: _emailController,
        enabled: !_isBusy,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.send,
        autocorrect: false,
        autofillHints: const [AutofillHints.email],
        onChanged: (_) {
          if (_errorMessage != null) setState(() => _errorMessage = null);
        },
        onSubmitted: (_) => _sendOtp(),
        decoration: InputDecoration(
          labelText: loc.emailAddressLabel,
          hintText: loc.emailAddressHint,
          prefixIcon: const Icon(Icons.email_outlined),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
          border: const OutlineInputBorder(borderRadius: AppRadius.borderSm),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton(
        onPressed: _isBusy ? null : _sendOtp,
        child: _isLoadingOtp
            ? SizedBox(
                width: AppDimensions.buttonInlineIconSize,
                height: AppDimensions.buttonInlineIconSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.buttonProgressStrokeWidth,
                  color: theme.colorScheme.onPrimary,
                ),
              )
            : Text(loc.otpSendCodeButton),
      ),
      const SizedBox(height: AppSpacing.xl),
      Row(
        children: [
          Expanded(
            child: Divider(
              color: customColors?.dividerColor ?? theme.dividerColor,
            ),
          ),
          Padding(
            padding: AppSpacing.edgeInsetsHMd,
            child: Text(
              loc.loginOrDivider,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: customColors?.dividerColor ?? theme.dividerColor,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      OutlinedButton.icon(
        onPressed: _isBusy ? null : _loginWithGoogle,
        icon: _isLoadingGoogle
            ? const SizedBox(
                width: AppDimensions.buttonInlineIconSize,
                height: AppDimensions.buttonInlineIconSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.buttonProgressStrokeWidth,
                ),
              )
            : Image.asset(
                'assets/google-logo.png',
                width: AppDimensions.buttonInlineIconSize,
                height: AppDimensions.buttonInlineIconSize,
              ),
        label: Text(loc.googleSignInButton),
      ),
    ];
  }

  List<Widget> _buildOtpStep(AppLocalizations loc, ThemeData theme) {
    final canVerify = _otpController.text.trim().length == _otpLength;

    return [
      Text(
        loc.otpCodeSentMessage(_sentEmail),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.xl),
      if (_errorMessage != null) ...[
        _buildErrorBanner(theme, _errorMessage!),
        const SizedBox(height: AppSpacing.md),
      ],
      TextField(
        controller: _otpController,
        enabled: !_isBusy,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        textAlign: TextAlign.center,
        maxLength: _otpLength,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: theme.textTheme.titleLarge
            ?.copyWith(letterSpacing: _otpLetterSpacing),
        onChanged: _onOtpChanged,
        onSubmitted: (_) => _verifyOtp(),
        decoration: InputDecoration(
          labelText: loc.otpCodeLabel,
          counterText: '',
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
          border: const OutlineInputBorder(borderRadius: AppRadius.borderSm),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton(
        onPressed: _isBusy || !canVerify ? null : _verifyOtp,
        child: _isLoadingOtp
            ? SizedBox(
                width: AppDimensions.buttonInlineIconSize,
                height: AppDimensions.buttonInlineIconSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.buttonProgressStrokeWidth,
                  color: theme.colorScheme.onPrimary,
                ),
              )
            : Text(loc.otpVerifyButton),
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton.tonal(
        onPressed: _isBusy || _resendCountdown > 0
            ? null
            : () => _sendOtp(isResend: true),
        child: Text(
          _resendCountdown > 0
              ? loc.otpResendCooldown(_resendCountdown)
              : loc.otpResendButton,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      FilledButton.tonal(
        onPressed: _isBusy ? null : _changeEmail,
        child: Text(loc.otpChangeEmailButton),
      ),
    ];
  }

  Widget _buildErrorBanner(ThemeData theme, String message) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.14),
        border: Border.all(color: theme.colorScheme.error),
        borderRadius: AppRadius.borderSm,
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
