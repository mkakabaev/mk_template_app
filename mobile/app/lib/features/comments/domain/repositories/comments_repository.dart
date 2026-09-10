import 'package:core/core.dart';

import '../entities/comments.dart';

abstract interface class CommentsRepository {
  FutureResult<Comments> getCommentsForPost(int postId);
}
