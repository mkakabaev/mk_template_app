import 'package:app/features/posts/posts.dart';
import 'package:core/core.dart';

import '../entities/comment_id.dart';
import '../entities/comments.dart';

abstract interface class CommentsRepository {
  ValueStream<ValueState<Comments>> commentsForPost(PostId postId);
  Future<ValueState<Comments>> reloadCommentsForPost(PostId postId);

  FutureResult<void> toggleLike(CommentId commentId);
  void subscribeToLikes(PostId postId);
  void unsubscribeFromLikes(PostId postId);
}
