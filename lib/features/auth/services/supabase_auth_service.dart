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

  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  bool get isPublicProfile => (userProfile?['is_public'] as bool?) ?? false;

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

  Future<void> fetchProfile() async {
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
        final displayName = metadata?['full_name'] ?? metadata?['name'] ?? '';
        final avatar = metadata?['avatar_url'] ?? metadata?['picture'] ?? '';

        if (response != null) {
          final currentUsername = response['username'] as String?;
          final currentAvatar = response['avatar_url'] as String?;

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
        final metadata = authResponse.user!.userMetadata;
        final displayName = metadata?['full_name'] ??
            metadata?['name'] ??
            googleUser.displayName ??
            '';
        final avatar = metadata?['avatar_url'] ??
            metadata?['picture'] ??
            googleUser.photoUrl ??
            '';

        try {
          await CloudDatabaseService.retryOnFutureJwt(
            () => _supabase.from('profiles').upsert({
              'id': authResponse.user!.id,
              'username': displayName,
              'avatar_url': avatar,
            }),
          );
        } catch (e, stackTrace) {
          ErrorService.log(e,
              stackTrace: stackTrace, reportToCrashlytics: false);
        }

        await fetchProfile();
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
