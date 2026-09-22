import 'package:app/features/posts/posts.dart';
import 'package:core/core.dart';

import '../entities/comments.dart';

abstract interface class CommentsRepository {
  ValueStream<ValueState<Comments>> commentsForPost(PostId postId);
  Future<ValueState<Comments>> reloadCommentsForPost(PostId postId);
}
