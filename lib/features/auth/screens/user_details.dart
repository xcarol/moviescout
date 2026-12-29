import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/core/theme/custom_colors.dart';
import 'package:moviescout/core/theme/app_breakpoints.dart';
import 'package:moviescout/features/auth/models/user_profile.dart';
import 'package:moviescout/features/auth/utils/avatar_image_processor.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/core/navigation/app_navigator.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/features/settings/widgets/username_dialog.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/core/services/cloud_database_service.dart';
import 'package:moviescout/features/watchlist/services/user_following_service.dart';
import 'package:moviescout/features/watchlist/services/watchlist_service.dart';
import 'package:moviescout/features/watchlist/widgets/user_title_chip.dart';
import 'package:moviescout/features/titles/widgets/title_chip.dart';
import 'package:moviescout/core/widgets/app_error_view.dart';
import 'package:moviescout/core/widgets/app_poster_image.dart';
import 'package:provider/provider.dart';

class UserDetails extends StatefulWidget {
  final UserProfile user;

  const UserDetails({
    super.key,
    required this.user,
  });

  @override
  State<UserDetails> createState() => _UserDetailsState();
}

class _UserDetailsState extends State<UserDetails> {
  late UserProfile _user;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isPublic = true;
  bool _isUpdatingAvatar = false;
  List<TmdbTitle> _pinnedTitles = [];
  List<TmdbTitle> _latestRatedTitles = [];

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _isPublic = widget.user.isPublic;
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final followingService =
        Provider.of<UserFollowingService>(context, listen: false);
    final data = await followingService.fetchUserDetails(_user.id);

    if (mounted) {
      setState(() {
        if (data['profile'] is UserProfile) {
          _user = data['profile'] as UserProfile;
        }
        _hasError = (data['hasError'] as bool?) ?? false;
        _isPublic = (data['isPublic'] as bool?) ?? _user.isPublic;
        _pinnedTitles = (data['pinnedTitles'] as List<TmdbTitle>?) ?? [];
        _latestRatedTitles =
            (data['latestRatedTitles'] as List<TmdbTitle>?) ?? [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final isCurrentUser = CloudDatabaseService.currentUser?.id == _user.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _user.username.isNotEmpty ? _user.username : 'User',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 60),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeader(context, isCurrentUser),
                Divider(color: customColors.dividerColor),
                if (_hasError)
                  AppErrorView(
                    title: AppLocalizations.of(context)!.errorMessageGeneric,
                    message: AppLocalizations.of(context)!.networkErrorMessage,
                    onRetry: _loadUserDetails,
                  )
                else if (!isCurrentUser && !_isPublic)
                  _privateProfileNotice(context)
                else ...[
                  _pinnedSection(context),
                  Divider(color: customColors.dividerColor),
                  _ratedSection(context),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _privateProfileNotice(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              loc.privateProfileMessage,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAvatarOptions() async {
    if (_isUpdatingAvatar) return;
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final customColors = theme.extension<CustomColors>();
    final hasAvatar = (_user.avatarUrl?.trim().isNotEmpty ?? false);

    final action = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: AppSpacing.edgeInsetsVSm,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(loc.avatarChangeButton),
                onTap: () => Navigator.of(sheetContext).pop('change'),
              ),
              if (hasAvatar)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: customColors?.destructiveAction ??
                        theme.colorScheme.error,
                  ),
                  title: Text(
                    loc.avatarRemoveButton,
                    style: TextStyle(
                      color: customColors?.destructiveAction ??
                          theme.colorScheme.error,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('remove'),
                ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'change') {
      await _pickAndUploadAvatar();
    } else if (action == 'remove') {
      await _removeAvatar();
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final loc = AppLocalizations.of(context)!;
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null || !mounted) return;

    setState(() => _isUpdatingAvatar = true);
    try {
      final rawBytes = await file.readAsBytes();
      final processed = await AvatarImageProcessor.toSquarePng(rawBytes);
      if (processed == null) {
        if (mounted) SnackMessage.showSnackBar(loc.avatarTooLargeError);
        return;
      }

      if (!mounted) return;
      final authService =
          Provider.of<SupabaseAuthService>(context, listen: false);
      final publicUrl = await authService.uploadAvatar(
        processed,
        extension: 'png',
        contentType: 'image/png',
      );
      if (!mounted) return;

      if (publicUrl != null) {
        setState(() {
          _user = _user.copyWith(avatarUrl: publicUrl);
        });
        SnackMessage.showSnackBar(loc.avatarUpdatedSuccess);
      } else {
        SnackMessage.showSnackBar(loc.avatarUploadError);
      }
    } catch (_) {
      if (mounted) SnackMessage.showSnackBar(loc.avatarInvalidTypeError);
    } finally {
      if (mounted) setState(() => _isUpdatingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    final loc = AppLocalizations.of(context)!;
    setState(() => _isUpdatingAvatar = true);
    try {
      final authService =
          Provider.of<SupabaseAuthService>(context, listen: false);
      final ok = await authService.removeAvatar();
      if (!mounted) return;
      if (ok) {
        setState(() {
          _user = _user.copyWith(avatarUrl: '');
        });
        SnackMessage.showSnackBar(loc.avatarRemovedSuccess);
      } else {
        SnackMessage.showSnackBar(loc.avatarUploadError);
      }
    } finally {
      if (mounted) setState(() => _isUpdatingAvatar = false);
    }
  }

  Widget _profileHeader(BuildContext context, bool isCurrentUser) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Center(
            child: GestureDetector(
              onTap: isCurrentUser ? _showAvatarOptions : null,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    child: ClipOval(
                      child: SizedBox(
                        width: 92,
                        height: 92,
                        child: AppPosterImage(
                          imageUrl: _user.avatarUrl,
                          fallbackType: PosterFallbackType.user,
                          aspectRatio: 1.0,
                          fit: BoxFit.cover,
                          fallbackFit: BoxFit.cover,
                          memCacheWidth: 184,
                          memCacheHeight: 184,
                        ),
                      ),
                    ),
                  ),
                  if (_isUpdatingAvatar)
                    Positioned.fill(
                      child: ClipOval(
                        child: ColoredBox(
                          color: colorScheme.surface.withValues(alpha: 0.65),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                  if (isCurrentUser && !_isUpdatingAvatar)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: AppSpacing.edgeInsetsAllXs,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.camera_alt_outlined,
                          size: 16,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isCurrentUser) const SizedBox(width: 28),
              Flexible(
                child: Text(
                  _user.username.isNotEmpty ? _user.username : 'Anonymous',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (isCurrentUser)
                IconButton(
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  padding: AppSpacing.edgeInsetsAllXs,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: loc.editUsernameTitle,
                  onPressed: () async {
                    final authService = Provider.of<SupabaseAuthService>(
                      context,
                      listen: false,
                    );
                    final updated = await UsernameDialog.show(
                      context,
                      initialUsername: authService.username,
                    );
                    if (updated && mounted) {
                      setState(() {
                        _user = _user.copyWith(username: authService.username);
                      });
                      SnackMessage.showSnackBar(loc.usernameUpdatedSuccess);
                    }
                  },
                ),
            ],
          ),
          if (isCurrentUser || _isPublic) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _countBadge(
                  context,
                  icon: Icons.remove_red_eye,
                  count: _user.watchlistCount,
                  label: loc.watchlistTitle,
                ),
                _countBadge(
                  context,
                  icon: Icons.rate_review,
                  count: _user.rateslistCount,
                  label: loc.rateslistTitle,
                ),
              ],
            ),
          ],
          if (!isCurrentUser) ...[
            const SizedBox(height: 16),
            _followButton(context),
          ],
        ],
      ),
    );
  }

  Widget _countBadge(
    BuildContext context, {
    required IconData icon,
    required int count,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _followButton(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Consumer<UserFollowingService>(
      builder: (context, followingService, _) {
        final isFollowing = followingService.isFollowing(_user.id);

        return SizedBox(
          width: 180,
          child: ElevatedButton.icon(
            onPressed: () async {
              final authService =
                  Provider.of<SupabaseAuthService>(context, listen: false);
              if (!authService.isLoggedIn) {
                context.toLogin();
                return;
              }

              if (isFollowing) {
                await followingService.unfollow(_user.id);
              } else {
                await followingService.follow(_user);
              }
            },
            icon: Icon(
              isFollowing ? Icons.check : Icons.person_add,
              size: 18,
            ),
            label: Text(
              isFollowing ? loc.following : loc.follow,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing
                  ? Theme.of(context).colorScheme.surfaceContainerHighest
                  : Theme.of(context).colorScheme.primary,
              foregroundColor: isFollowing
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        );
      },
    );
  }

  Widget _pinnedSection(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Icon(
                Icons.push_pin,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                loc.watchingNow,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_pinnedTitles.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                loc.noWatchingNowTitles,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: CARD_HEIGHT + 10,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: _pinnedTitles.length,
              itemBuilder: (context, index) {
                final watchlistService =
                    Provider.of<WatchlistService>(context, listen: false);
                return UserTitleChip(
                  title: _pinnedTitles[index],
                  tmdbListService: watchlistService,
                );
              },
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _ratedSection(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Icon(
                Icons.star,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                loc.latestRatedTitles,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_latestRatedTitles.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                loc.noRatedTitles,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: CARD_HEIGHT + 10,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: _latestRatedTitles.length,
              itemBuilder: (context, index) {
                final watchlistService =
                    Provider.of<WatchlistService>(context, listen: false);
                final title = _latestRatedTitles[index];
                return UserTitleChip(
                  title: title,
                  tmdbListService: watchlistService,
                  userRating: title.rating,
                );
              },
            ),
          ),
      ],
    );
  }
}
