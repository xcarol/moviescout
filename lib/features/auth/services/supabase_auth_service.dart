import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:moviescout/core/navigation/app_navigator.dart';
import 'package:moviescout/core/navigation/deep_link_service.dart';
import 'package:moviescout/core/services/app_service.dart';
import 'package:moviescout/core/services/error_service.dart';
import 'package:moviescout/core/services/cloud_database_service.dart';
import 'package:moviescout/core/utils/app_constants.dart';
import 'package:moviescout/core/utils/save_logs.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/features/settings/services/preferences_service.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/main.dart';

enum OtpAuthResult { success, rateLimited, invalidCode, error }

class SupabaseAuthService extends ChangeNotifier {
  static final SupabaseAuthService _instance = SupabaseAuthService._internal();
  factory SupabaseAuthService() => _instance;

  Map<String, dynamic>? userProfile;
  bool _isManualSignOut = false;
  Future<void>? _activeCleanup;

  SupabaseAuthService._internal() {
    if (_supabase.auth.currentUser != null) {
      unawaited(
        PreferencesService().prefs.setBool(AppConstants.wasLoggedIn, true),
      );
      fetchProfile();
    } else if (PreferencesService().prefs.getBool(AppConstants.wasLoggedIn) ??
        false) {
      unawaited(Future.microtask(_handleUnexpectedSignOut));
    }
    _supabase.auth.onAuthStateChange.listen(
      (data) async {
        if (data.event == AuthChangeEvent.signedOut) {
          await saveLogs([
            '== AUTH ==',
            'AuthChangeEvent.signedOut (reason: ${data.signOutReason?.name ?? 'unknown'})',
            '== AUTH ==',
          ]);
          if (!_isManualSignOut) {
            await _handleUnexpectedSignOut();
            return;
          }
        }
        if (_supabase.auth.currentUser != null) {
          await PreferencesService()
              .prefs
              .setBool(AppConstants.wasLoggedIn, true);
          await fetchProfile();
        } else {
          userProfile = null;
        }
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        // Auto-refresh ticks emit retryable network errors while offline;
        // letting them go unhandled floods the persistent log buffer.
        if (ErrorService.isNetworkError(error)) {
          debugPrint('Auth network error: $error');
          return;
        }
        ErrorService.log(
          error,
          stackTrace: stackTrace,
          userMessage: 'Auth state change error',
        );
      },
    );
  }

  final _supabase = Supabase.instance.client;

  static const String _avatarBucket = 'avatars';
  static const List<String> _avatarExtensions = ['webp', 'png', 'jpg'];
  static const int maxAvatarBytes = 204800;

  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  bool get isPublicProfile => (userProfile?['is_public'] as bool?) ?? false;

  String get avatarUrl {
    final user = _supabase.auth.currentUser;
    if (user == null) return '';
    final profileAvatar = (userProfile?['avatar_url'] as String?)?.trim() ?? '';
    if (profileAvatar.isNotEmpty) return profileAvatar;
    final meta = user.userMetadata;
    final metaAvatar = (meta?['avatar_url'] as String?)?.trim() ?? '';
    if (metaAvatar.isNotEmpty) return metaAvatar;
    return (meta?['picture'] as String?)?.trim() ?? '';
  }

  List<String> _userAvatarPaths(String userId) {
    return _avatarExtensions.map((ext) => '$userId/avatar.$ext').toList();
  }

  Future<void> _deleteAvatarFiles(
    String userId, {
    String? keepExtension,
  }) async {
    final paths = _avatarExtensions
        .where((ext) => ext != keepExtension)
        .map((ext) => '$userId/avatar.$ext')
        .toList();
    if (paths.isEmpty) return;
    try {
      await _supabase.storage.from(_avatarBucket).remove(paths);
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        stackTrace: stackTrace,
        reportToCrashlytics: false,
      );
    }
  }

  Future<String?> uploadAvatar(
    Uint8List bytes, {
    String extension = 'png',
    String contentType = 'image/png',
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null ||
        bytes.isEmpty ||
        bytes.lengthInBytes > maxAvatarBytes ||
        !_avatarExtensions.contains(extension)) {
      return null;
    }

    final objectPath = '${user.id}/avatar.$extension';
    try {
      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase.storage.from(_avatarBucket).uploadBinary(
              objectPath,
              bytes,
              fileOptions: FileOptions(
                upsert: true,
                cacheControl: '31536000',
                contentType: contentType,
              ),
            ),
      );

      final publicUrl =
          '${_supabase.storage.from(_avatarBucket).getPublicUrl(objectPath)}?v=${DateTime.now().millisecondsSinceEpoch}';

      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase
            .from('profiles')
            .update({'avatar_url': publicUrl}).eq('id', user.id),
      );

      await _deleteAvatarFiles(user.id, keepExtension: extension);

      if (userProfile != null) {
        userProfile!['avatar_url'] = publicUrl;
      } else {
        userProfile = {'id': user.id, 'avatar_url': publicUrl};
      }
      notifyListeners();
      return publicUrl;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error uploading avatar',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<bool> removeAvatar() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    try {
      await _deleteAvatarFiles(user.id);
      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase
            .from('profiles')
            .update({'avatar_url': ''}).eq('id', user.id),
      );
      if (userProfile != null) {
        userProfile!['avatar_url'] = '';
      } else {
        userProfile = {'id': user.id, 'avatar_url': ''};
      }
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error removing avatar',
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  String get username {
    final user = _supabase.auth.currentUser;
    if (user == null) return '';
    final profileUsername = (userProfile?['username'] as String?)?.trim() ?? '';
    if (profileUsername.isNotEmpty) return profileUsername;
    return _defaultUsernameFromUser(user);
  }

  static final RegExp _controlCharsRegex = RegExp(r'[\u0000-\u001F\u007F]');

  static bool isValidUsername(String raw) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty &&
        trimmed.length <= 50 &&
        !_controlCharsRegex.hasMatch(trimmed);
  }

  String _defaultUsernameFromUser(User user, {String? fallbackName}) {
    final metadata = user.userMetadata;
    final fullName = (metadata?['full_name'] as String?)?.trim() ?? '';
    if (fullName.isNotEmpty) return fullName;
    final name = (metadata?['name'] as String?)?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final fallback = fallbackName?.trim() ?? '';
    if (fallback.isNotEmpty) return fallback;
    final email = user.email?.trim() ?? '';
    if (email.contains('@')) {
      final localPart = email.split('@').first.trim();
      if (localPart.isNotEmpty) return localPart;
    }
    return '';
  }

  Future<bool> updateUsername(String newUsername) async {
    final user = _supabase.auth.currentUser;
    final trimmed = newUsername.trim();
    if (user == null || !isValidUsername(trimmed)) return false;

    try {
      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase
            .from('profiles')
            .update({'username': trimmed}).eq('id', user.id),
      );
      if (userProfile != null) {
        userProfile!['username'] = trimmed;
      } else {
        userProfile = {'id': user.id, 'username': trimmed};
      }
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error updating username',
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> setPublicProfile(bool isPublic) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase
            .from('profiles')
            .update({'is_public': isPublic}).eq('id', user.id),
      );
      if (userProfile != null) {
        userProfile!['is_public'] = isPublic;
      } else {
        userProfile = {'id': user.id, 'is_public': isPublic};
      }
      notifyListeners();
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error updating profile privacy',
        stackTrace: stackTrace,
        showSnackBar: true,
      );
    }
  }

  Future<void> fetchProfile({
    String? fallbackDisplayName,
    String? fallbackAvatarUrl,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await CloudDatabaseService.retryOnFutureJwt(
          () => _supabase
              .from('profiles')
              .select()
              .eq('id', user.id)
              .maybeSingle(),
        );
        final metadata = user.userMetadata;
        final displayName = _defaultUsernameFromUser(
          user,
          fallbackName: fallbackDisplayName,
        );
        final avatar =
            ((metadata?['avatar_url'] as String?)?.trim() ?? '').isNotEmpty
                ? (metadata?['avatar_url'] as String).trim()
                : ((metadata?['picture'] as String?)?.trim() ?? '').isNotEmpty
                    ? (metadata?['picture'] as String).trim()
                    : (fallbackAvatarUrl?.trim() ?? '');

        if (response != null) {
          final currentUsername = (response['username'] as String?)?.trim();
          final currentAvatar = (response['avatar_url'] as String?)?.trim();

          final needsUsername =
              (currentUsername == null || currentUsername.isEmpty) &&
                  displayName.isNotEmpty;
          final needsAvatar =
              (currentAvatar == null || currentAvatar.isEmpty) &&
                  avatar.isNotEmpty;

          if (needsUsername || needsAvatar) {
            final updates = <String, dynamic>{};
            if (needsUsername) updates['username'] = displayName;
            if (needsAvatar) updates['avatar_url'] = avatar;

            try {
              await CloudDatabaseService.retryOnFutureJwt(
                () => _supabase
                    .from('profiles')
                    .update(updates)
                    .eq('id', user.id),
              );
              response.addAll(updates);
            } catch (e, stackTrace) {
              ErrorService.log(
                e,
                userMessage: 'Error updating user profile',
                stackTrace: stackTrace,
              );
            }
          }

          userProfile = response;
          notifyListeners();
        } else {
          try {
            await CloudDatabaseService.retryOnFutureJwt(
              () => _supabase.from('profiles').upsert({
                'id': user.id,
                'username': displayName,
                'avatar_url': avatar,
                'is_public': false,
              }),
            );
            userProfile = {
              'id': user.id,
              'username': displayName,
              'avatar_url': avatar,
              'is_public': false,
            };
            notifyListeners();
          } catch (e, stackTrace) {
            ErrorService.log(
              e,
              userMessage: 'Error creating user profile',
              stackTrace: stackTrace,
            );
          }
        }
      }
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error fetching user profile',
        stackTrace: stackTrace,
      );
    }
  }

  bool _isRateLimitError(AuthException e) {
    final msg = e.message.toLowerCase();
    return e.statusCode == '429' ||
        msg.contains('rate limit') ||
        msg.contains('too many') ||
        msg.contains('for security purposes');
  }

  Future<void> syncUserLocale(String languageCode) async {
    final user = _supabase.auth.currentUser;
    final trimmed = languageCode.trim();
    if (user == null || trimmed.isEmpty) return;
    if ((user.userMetadata?['locale'] as String?)?.trim() == trimmed) return;

    try {
      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase.auth.updateUser(
          UserAttributes(data: {'locale': trimmed}),
        ),
      );
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error syncing user locale',
        stackTrace: stackTrace,
        reportToCrashlytics: false,
      );
    }
  }

  Future<OtpAuthResult> sendEmailOtp(String email, {String? locale}) async {
    try {
      final trimmedLocale = locale?.trim();
      await _supabase.auth.signInWithOtp(
        email: email.trim(),
        shouldCreateUser: true,
        data: (trimmedLocale != null && trimmedLocale.isNotEmpty)
            ? {'locale': trimmedLocale}
            : null,
      );
      return OtpAuthResult.success;
    } on AuthException catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error sending email OTP',
        stackTrace: stackTrace,
        reportToCrashlytics: false,
      );
      return _isRateLimitError(e)
          ? OtpAuthResult.rateLimited
          : OtpAuthResult.error;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error sending email OTP',
        stackTrace: stackTrace,
      );
      return OtpAuthResult.error;
    }
  }

  Future<OtpAuthResult> verifyEmailOtp(String email, String token) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email.trim(),
        token: token.trim(),
        type: OtpType.email,
      );
      if (response.user != null) {
        await fetchProfile();
        return OtpAuthResult.success;
      }
      return OtpAuthResult.invalidCode;
    } on AuthException catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error verifying email OTP',
        stackTrace: stackTrace,
        reportToCrashlytics: false,
      );
      if (_isRateLimitError(e)) return OtpAuthResult.rateLimited;
      return OtpAuthResult.invalidCode;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error verifying email OTP',
        stackTrace: stackTrace,
      );
      return OtpAuthResult.error;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        return await _supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: '${Uri.base.origin}/',
        );
      }

      final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];
      if (webClientId == null || webClientId.isEmpty) {
        throw Exception('GOOGLE_WEB_CLIENT_ID not found in .env');
      }

      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        clientId: kIsWeb ? webClientId : null,
        serverClientId: kIsWeb ? null : webClientId,
      );

      final googleUser = await googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Google idToken not found');
      }

      final authResponse = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      if (authResponse.user != null) {
        // Delegate to fetchProfile so an existing custom username is never overwritten.
        await fetchProfile(
          fallbackDisplayName: googleUser.displayName,
          fallbackAvatarUrl: googleUser.photoUrl,
        );
        return true;
      }
      return false;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error sign in with Google',
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> _handleUnexpectedSignOut() {
    final inFlight = _activeCleanup;
    if (inFlight != null) return inFlight;

    final future = _performFullCleanup().whenComplete(() {
      _activeCleanup = null;
    });
    _activeCleanup = future;
    return future;
  }

  Future<void> _disconnectGoogleSignIn() async {
    if (kIsWeb) return;
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        stackTrace: stackTrace,
        reportToCrashlytics: false,
      );
    }
  }

  Future<void> _performFullCleanup() async {
    userProfile = null;
    await PreferencesService().prefs.setBool(AppConstants.wasLoggedIn, false);
    await _disconnectGoogleSignIn();
    await AppService().clearUserData();
    notifyListeners();
    _showSessionExpiredMessage();
  }

  void _showSessionExpiredMessage() {
    void show() {
      final context = scaffoldMessengerKey.currentContext ??
          DeepLinkService().navigatorKey.currentContext;
      final loc = context != null ? AppLocalizations.of(context) : null;
      final message = loc?.sessionExpiredMessage ??
          'Your session was closed unexpectedly. Please sign in again.';
      final actionLabel = loc?.login ?? 'Login';

      SnackMessage.showActionSnackBar(
        message: message,
        actionLabel: actionLabel,
        onAction: () {
          DeepLinkService().navigatorKey.currentContext?.toLogin();
        },
      );
    }

    if (scaffoldMessengerKey.currentState != null) {
      show();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => show());
    }
  }

  Future<void> signOut() async {
    _isManualSignOut = true;
    try {
      await _disconnectGoogleSignIn();
      await _supabase.auth.signOut(scope: SignOutScope.local);
      await PreferencesService().prefs.setBool(AppConstants.wasLoggedIn, false);
      userProfile = null;
      notifyListeners();
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error on sign out',
        stackTrace: stackTrace,
      );
    } finally {
      _isManualSignOut = false;
    }
  }

  Future<bool> deleteAccount() async {
    _isManualSignOut = true;
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      try {
        await _supabase.storage
            .from(_avatarBucket)
            .remove(_userAvatarPaths(user.id));
      } catch (e, stackTrace) {
        ErrorService.log(
          e,
          stackTrace: stackTrace,
          reportToCrashlytics: false,
        );
      }

      await CloudDatabaseService.retryOnFutureJwt(
        () => _supabase.rpc('delete_user_account'),
      );

      await _disconnectGoogleSignIn();

      await _supabase.auth.signOut(scope: SignOutScope.local);
      await PreferencesService().prefs.setBool(AppConstants.wasLoggedIn, false);
      userProfile = null;
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      ErrorService.log(
        e,
        userMessage: 'Error deleting account',
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      _isManualSignOut = false;
    }
  }
}
