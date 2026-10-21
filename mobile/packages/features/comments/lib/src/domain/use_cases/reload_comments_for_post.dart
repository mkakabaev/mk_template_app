import 'package:injectable/injectable.dart';
import 'package:posts/posts.dart';

import 'package:core/core.dart';

import '../entities/comments.dart';
import '../repositories/comments_repository.dart';

@injectable
class ReloadCommentsForPostUseCase {
  final CommentsRepository _repository;

  const ReloadCommentsForPostUseCase(this._repository);

  Future<ValueState<Comments>> call(PostId postId) => _repository.reloadCommentsForPost(postId);
}
