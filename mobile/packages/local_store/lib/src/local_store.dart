import 'dtos/local_comment_dto.dart';
import 'dtos/local_post_dto.dart';
import 'dtos/local_user_dto.dart';

export 'dtos/local_comment_dto.dart';
export 'dtos/local_post_dto.dart';
export 'dtos/local_user_dto.dart';

/// Compile-time [LocalStore] engine, selected by the app composition root.
enum LocalStoreEngine { drift, hive }

/// Disk-backed cache for feed entities. Implementations: Drift and Hive CE.
///
/// List order from watch/get is **not** part of the contract; callers sort if needed.
/// Does **not** store auth tokens — credentials stay in SecureStorage.
/// Does **not** store the signed-in user id — auth session is the source of truth.
/// Callers clear all cached rows on sign-out (and before establish after sign-out).
abstract interface class LocalStore {
  Future<LocalUserDto?> getUser(String userId);
  Future<void> replaceUser(LocalUserDto user);

  Future<List<LocalUserDto>> getUsers();
  Future<void> replaceUsers(List<LocalUserDto> users);

  Stream<List<LocalPostDto>> watchPostsForUser(String userId);
  Future<List<LocalPostDto>> getPostsForUser(String userId);
  Future<void> replacePostsForUser(String userId, List<LocalPostDto> posts);

  /// Updates like fields on a cached post. No-op when that post is not stored.
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe});

  Stream<List<LocalCommentDto>> watchCommentsForPost(String postId);
  Future<List<LocalCommentDto>> getCommentsForPost(String postId);
  Future<void> replaceCommentsForPost(String postId, List<LocalCommentDto> comments);

  /// Updates like fields on a cached comment. No-op when that comment is not stored.
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe});

  /// Removes every cached profile, post, and comment.
  ///
  /// Like flags belong to the signed-in viewer, so a viewer change drops the whole cache.
  Future<void> clearAll();
}
