import 'package:moviescout/core/services/error_service.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/titles/repositories/cloud_title_repository.dart';
import 'package:moviescout/features/titles/repositories/local_title_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TitleCommentService {
  static Future<void> fetchAndSyncComments({
    required int tmdbId,
    required String mediaType,
  }) async {
    try {
      final cloudRepo = CloudTitleRepository();
      final comments = await cloudRepo.fetchTitleComments(
        tmdbId: tmdbId,
        mediaType: mediaType,
      );
      final localRepo = LocalTitleRepository();
      await localRepo.syncCommentsForTitle(
        tmdbId,
        mediaType,
        comments,
      );
    } catch (error, stackTrace) {
      ErrorService.log(error, stackTrace: stackTrace);
    }
  }

  static Future<bool> saveComment({
    required TmdbTitle title,
    required User user,
    required String comment,
    required bool isPublic,
  }) async {
    try {
      final cloudRepo = CloudTitleRepository();
      final saved = await cloudRepo.upsertComment(
        userId: user.id,
        tmdbId: title.tmdbId,
        mediaType: title.mediaType,
        comment: comment,
        isPublic: isPublic,
      );
      final localRepo = LocalTitleRepository();
      await localRepo.saveComment(saved);
      return true;
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        showSnackBar: true,
      );
      return false;
    }
  }

  static Future<bool> deleteComment({
    required TmdbTitle title,
    required User user,
    required TitleComment existingComment,
  }) async {
    try {
      final cloudRepo = CloudTitleRepository();
      await cloudRepo.deleteComment(
        userId: user.id,
        tmdbId: title.tmdbId,
        mediaType: title.mediaType,
      );
      final localRepo = LocalTitleRepository();
      await localRepo.deleteComment(existingComment.id);
      return true;
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        showSnackBar: true,
      );
      return false;
    }
  }
}
