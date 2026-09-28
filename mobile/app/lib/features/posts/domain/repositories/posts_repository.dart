import 'package:core/core.dart';

import 'package:app/features/users/users.dart';

import '../entities/post_id.dart';
import '../entities/posts.dart';

abstract interface class PostsRepository {
  ValueStream<ValueState<Posts>> postsForUser(UserId userId);
  Future<ValueState<Posts>> reloadPostsForUser(UserId userId);

  FutureResult<void> toggleLike(PostId postId);
  void subscribeToLikes(UserId userId);
  void unsubscribeFromLikes(UserId userId);
}
