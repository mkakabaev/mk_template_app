import 'package:injectable/injectable.dart';

import 'package:core/core.dart';
import 'package:posts/posts.dart';

import '../entities/comments.dart';
import '../repositories/comments_repository.dart';

@injectable
class ObserveCommentsForPostUseCase {
  final CommentsRepository _repository;

  const ObserveCommentsForPostUseCase(this._repository);

  ValueStream<ValueState<Comments>> call(PostId postId) {
    final stream = _repository.commentsForPost(postId);
    // Cache-then-network: always refresh; UI keeps any existing local snapshot.
    final _ = _repository.reloadCommentsForPost(postId);
    return stream;
  }
}
