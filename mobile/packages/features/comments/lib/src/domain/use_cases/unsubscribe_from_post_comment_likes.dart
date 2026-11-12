import 'package:injectable/injectable.dart';

import 'package:posts/posts.dart';

import '../repositories/comments_repository.dart';

@injectable
class const UnsubscribeFromPostCommentLikesUseCase(final CommentsRepository _repository) {
  void call(PostId postId) => _repository.unsubscribeFromLikes(postId);
}
