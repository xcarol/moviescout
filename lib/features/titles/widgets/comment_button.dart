import 'package:material_ui/material_ui.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/titles/repositories/local_title_repository.dart';
import 'package:moviescout/features/titles/services/title_comment_service.dart';
import 'package:moviescout/features/auth/services/supabase_auth_service.dart';
import 'package:moviescout/core/utils/snack_bar.dart';
import 'package:moviescout/features/titles/widgets/comment_dialog.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Widget commentButton(
  BuildContext context,
  TmdbTitle title,
) {
  return Consumer<SupabaseAuthService>(
    builder: (context, authService, _) {
      final user = authService.currentUser;
      final localRepo = LocalTitleRepository();

      return StreamBuilder<List<TitleComment>>(
        stream: localRepo.watchCommentsForTitle(title.tmdbId, title.mediaType),
        builder: (context, snapshot) {
          final comments = snapshot.data ?? const [];
          final TitleComment? userComment = user != null
              ? comments.where((c) => c.userId == user.id).firstOrNull
              : null;

          final bool hasComment = userComment != null;
          final loc = AppLocalizations.of(context)!;

          return IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: hasComment ? loc.editComment : loc.addComment,
            icon: Icon(
              hasComment ? Icons.chat_bubble : Icons.chat_bubble_outline,
              size: 20,
              color: hasComment
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).disabledColor,
            ),
            onPressed: () => _handleCommentPressed(
              context,
              title,
              user,
              userComment,
              loc,
            ),
          );
        },
      );
    },
  );
}

void _handleCommentPressed(
  BuildContext context,
  TmdbTitle title,
  User? user,
  TitleComment? userComment,
  AppLocalizations loc,
) {
  if (user == null) {
    SnackMessage.showSnackBar(loc.signInToComment);
    return;
  }

  CommentDialog.show(
    context,
    title: title,
    initialComment: userComment,
    onSave: (text, isPublic) => TitleCommentService.saveComment(
      title: title,
      user: user,
      comment: text,
      isPublic: isPublic,
    ),
    onDelete: userComment != null
        ? () => TitleCommentService.deleteComment(
              title: title,
              user: user,
              existingComment: userComment,
            )
        : null,
  );
}
