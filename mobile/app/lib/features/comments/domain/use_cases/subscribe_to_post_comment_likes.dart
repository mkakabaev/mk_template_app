import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';

import '../repositories/comments_repository.dart';

@injectable
class SubscribeToPostCommentLikesUseCase {
  final CommentsRepository _repository;

  const SubscribeToPostCommentLikesUseCase(this._repository);

  void call(PostId postId) => _repository.subscribeToLikes(postId);
}
