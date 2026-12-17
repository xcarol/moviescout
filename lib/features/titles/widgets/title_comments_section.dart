import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/titles/repositories/local_title_repository.dart';
import 'package:moviescout/features/titles/services/title_comment_service.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/features/titles/widgets/comment_dialog.dart';
import 'package:moviescout/core/widgets/expandable_text.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TitleCommentsSection extends StatefulWidget {
  final TmdbTitle title;

  const TitleCommentsSection({
    super.key,
    required this.title,
  });

  @override
  State<TitleCommentsSection> createState() => _TitleCommentsSectionState();
}

class _TitleCommentsSectionState extends State<TitleCommentsSection> {
  bool _isTogglingVisibility = false;

  @override
  void initState() {
    super.initState();
    _fetchAndSyncComments();
  }

  @override
  void didUpdateWidget(covariant TitleCommentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title.tmdbId != widget.title.tmdbId ||
        oldWidget.title.mediaType != widget.title.mediaType) {
      _fetchAndSyncComments();
    }
  }

  Future<void> _fetchAndSyncComments() async {
    await TitleCommentService.fetchAndSyncComments(
      tmdbId: widget.title.tmdbId,
      mediaType: widget.title.mediaType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final localRepo = LocalTitleRepository();
    final authService = Provider.of<SupabaseAuthService>(context);
    final currentUser = authService.currentUser;

    return StreamBuilder<List<TitleComment>>(
      stream: localRepo.watchCommentsForTitle(
        widget.title.tmdbId,
        widget.title.mediaType,
      ),
      builder: (context, snapshot) {
        final allComments = snapshot.data ?? const [];
        final comments = allComments
            .where((c) =>
                c.isPublic ||
                (currentUser != null && c.userId == currentUser.id))
            .toList();
        final TitleComment? userComment = currentUser != null
            ? comments.where((c) => c.userId == currentUser.id).firstOrNull
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _commentsHeader(loc, comments.length, userComment),
            const SizedBox(height: AppSpacing.md),
            if (comments.isEmpty)
              _emptyCommentsPlaceholder(loc)
            else
              _commentsList(comments, currentUser),
          ],
        );
      },
    );
  }

  Widget _commentsHeader(
    AppLocalizations loc,
    int commentCount,
    TitleComment? userComment,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${loc.comments} ($commentCount)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (userComment == null)
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: loc.addComment,
            onPressed: _openAddCommentDialog,
          ),
      ],
    );
  }

  Widget _emptyCommentsPlaceholder(AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Text(
        loc.noCommentsYet,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }

  Widget _commentsList(
    List<TitleComment> comments,
    User? currentUser,
  ) {
    final loc = AppLocalizations.of(context)!;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comments.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final comment = comments[index];
        final isAuthor =
            currentUser != null && comment.userId == currentUser.id;
        return _commentCard(comment, isAuthor, loc);
      },
    );
  }

  Widget _commentCard(
    TitleComment comment,
    bool isAuthor,
    AppLocalizations loc,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: _commentCardDecoration(isAuthor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _commentCardHeader(comment, isAuthor, loc),
          const SizedBox(height: AppSpacing.sm),
          _commentCardBody(comment),
        ],
      ),
    );
  }

  BoxDecoration _commentCardDecoration(bool isAuthor) {
    final colorScheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: AppRadius.borderMd,
      border: Border.all(
        color: isAuthor
            ? colorScheme.primary.withValues(alpha: 0.5)
            : colorScheme.outlineVariant.withValues(alpha: 0.3),
        width: isAuthor ? 1.5 : 1,
      ),
    );
  }

  Widget _commentCardHeader(
    TitleComment comment,
    bool isAuthor,
    AppLocalizations loc,
  ) {
    final authorName = isAuthor
        ? loc.you
        : (comment.username != null && comment.username!.isNotEmpty
            ? comment.username!
            : loc.user);

    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final dateStr =
        DateFormat.yMMMMd(localeTag).add_Hm().format(comment.updatedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _commentAuthorBadge(
                authorName,
                isAuthor,
                comment.isPublic,
                loc,
              ),
            ),
            if (isAuthor) ...[
              const SizedBox(width: AppSpacing.sm),
              _commentActions(comment, loc),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          dateStr,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _commentAuthorBadge(
    String authorName,
    bool isAuthor,
    bool isPublic,
    AppLocalizations loc,
  ) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.account_circle,
          size: 20,
          color: isAuthor
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            authorName,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isAuthor
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
        if (isAuthor) ...[
          const SizedBox(width: AppSpacing.sm),
          _visibilityBadge(isPublic, loc),
        ],
      ],
    );
  }

  Widget _visibilityBadge(bool isPublic, AppLocalizations loc) {
    final theme = Theme.of(context);
    final color = isPublic
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: isPublic
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.borderXs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPublic ? Icons.public : Icons.lock_outline,
            size: 12,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            isPublic ? loc.publicCommentBadge : loc.privateCommentBadge,
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _commentActions(
    TitleComment comment,
    AppLocalizations loc,
  ) {
    final theme = Theme.of(context);
    final compactStyle = IconButton.styleFrom(
      minimumSize: const Size(24, 24),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isTogglingVisibility)
          const SizedBox(
            width: 24,
            height: 24,
            child: Padding(
              padding: EdgeInsets.all(3),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          IconButton(
            icon: Icon(
              comment.isPublic ? Icons.public : Icons.lock_outline,
              size: 18,
              color: comment.isPublic
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            style: compactStyle,
            tooltip: comment.isPublic
                ? loc.makeCommentPrivate
                : loc.makeCommentPublic,
            onPressed: () => _toggleCommentVisibility(comment),
          ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 18),
          style: compactStyle,
          tooltip: loc.editComment,
          onPressed: _isTogglingVisibility
              ? null
              : () => _openEditCommentDialog(comment),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          icon: Icon(
            Icons.delete_outline,
            size: 18,
            color: theme.colorScheme.error,
          ),
          style: compactStyle,
          tooltip: loc.deleteComment,
          onPressed: _isTogglingVisibility
              ? null
              : () => _confirmAndDeleteComment(comment),
        ),
      ],
    );
  }

  Future<void> _toggleCommentVisibility(TitleComment comment) async {
    if (_isTogglingVisibility) return;
    final currentUser =
        Provider.of<SupabaseAuthService>(context, listen: false).currentUser;
    if (currentUser == null) return;

    setState(() => _isTogglingVisibility = true);
    try {
      await TitleCommentService.saveComment(
        title: widget.title,
        user: currentUser,
        comment: comment.comment,
        isPublic: !comment.isPublic,
      );
    } finally {
      if (mounted) {
        setState(() => _isTogglingVisibility = false);
      }
    }
  }

  Widget _commentCardBody(TitleComment comment) {
    return ExpandableText(
      text: comment.comment,
      initialMaxLines: 3,
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }

  void _openAddCommentDialog() {
    final authService =
        Provider.of<SupabaseAuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    if (currentUser == null) {
      SnackMessage.showSnackBar(AppLocalizations.of(context)!.signInToComment);
      return;
    }

    CommentDialog.show(
      context,
      title: widget.title,
      onSave: (text, isPublic) => TitleCommentService.saveComment(
        title: widget.title,
        user: currentUser,
        comment: text,
        isPublic: isPublic,
      ),
    );
  }

  void _openEditCommentDialog(TitleComment comment) {
    final currentUser =
        Provider.of<SupabaseAuthService>(context, listen: false).currentUser;
    if (currentUser == null) return;

    CommentDialog.show(
      context,
      title: widget.title,
      initialComment: comment,
      onSave: (text, isPublic) => TitleCommentService.saveComment(
        title: widget.title,
        user: currentUser,
        comment: text,
        isPublic: isPublic,
      ),
      onDelete: () => TitleCommentService.deleteComment(
        title: widget.title,
        user: currentUser,
        existingComment: comment,
      ),
    );
  }

  Future<void> _confirmAndDeleteComment(TitleComment comment) async {
    final currentUser =
        Provider.of<SupabaseAuthService>(context, listen: false).currentUser;
    if (currentUser == null) return;

    final loc = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.deleteComment),
        content: Text(loc.deleteCommentConfirm),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await TitleCommentService.deleteComment(
        title: widget.title,
        user: currentUser,
        existingComment: comment,
      );
    }
  }
}
