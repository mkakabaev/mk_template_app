import 'package:core/core.dart';

import 'package:app/di/di.dart';

import '../entities/comments.dart';
import '../repositories/comments_repository.dart';

@injectable
class ReloadCommentsForPostUseCase {
  final CommentsRepository _repository;

  const ReloadCommentsForPostUseCase(this._repository);

  Future<ValueState<Comments>> call(int postId) => _repository.reloadCommentsForPost(postId);
}
