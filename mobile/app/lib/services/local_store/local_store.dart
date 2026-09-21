import 'dtos/local_comment_dto.dart';
import 'dtos/local_post_dto.dart';
import 'dtos/local_user_dto.dart';

export 'dtos/local_comment_dto.dart';
export 'dtos/local_post_dto.dart';
export 'dtos/local_user_dto.dart';

/// Compile-time [LocalStore] engine, selected via [AppConfig.localStoreEngine].
enum LocalStoreEngine { drift, hive }

/// Disk-backed cache for feed entities. Implementations: Drift now, Hive later.
///
/// List order from watch/get is **not** part of the contract; callers sort if needed.
/// Does **not** store auth tokens — credentials stay in SecureStorage.
abstract interface class LocalStore {
  Future<LocalUserDto?> getUser(int userId);
  Future<void> replaceUser(LocalUserDto user);

  Stream<List<LocalPostDto>> watchPostsForUser(int userId);
  Future<List<LocalPostDto>> getPostsForUser(int userId);
  Future<void> replacePostsForUser(int userId, List<LocalPostDto> posts);

  Stream<List<LocalCommentDto>> watchCommentsForPost(int postId);
  Future<List<LocalCommentDto>> getCommentsForPost(int postId);
  Future<void> replaceCommentsForPost(int postId, List<LocalCommentDto> comments);

  /// Removes profile, posts, and related comments for [userId] — e.g. logout / user switch.
  Future<void> clearUserData(int userId);

  Future<void> close();
}
