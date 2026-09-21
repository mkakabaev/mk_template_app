import 'package:core/core.dart';

import '../entities/comments.dart';

abstract interface class CommentsRepository {
  ValueStream<ValueState<Comments>> commentsForPost(int postId);
  Future<ValueState<Comments>> reloadCommentsForPost(int postId);
}
