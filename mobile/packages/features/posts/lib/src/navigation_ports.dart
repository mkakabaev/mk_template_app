import 'package:users/users.dart';

import 'domain/entities/post_id.dart';

abstract interface class OpenPostComments() {
  void push({required PostId postId});
}

/// Opens the riverpod comments page from the riverpod posts page.
/// Distinct from [OpenPostComments] so `/posts-riverpod` does not push into the
/// shell-backed `/posts/.../comments` route (see `pushReentersShell`).
///
/// Same app destination as [SwitchToCommentsRiverpod] (`CommentsRiverpodRoute`);
/// two ports / one route is intentional.
abstract interface class OpenPostCommentsRiverpod() {
  void push({required PostId postId});
}

abstract interface class SwitchToPostsRiverpod() {
  void push({required UserId? userId});
}
