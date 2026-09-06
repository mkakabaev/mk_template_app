import 'package:core/core.dart';
import 'package:app/di/di.dart';

import '../entities/comments.dart';
import '../repositories/comments_repository.dart';

@injectable
class GetCommentsForPostUseCase {
  final CommentsRepository _repository;

  const GetCommentsForPostUseCase(this._repository);

  FutureResult<Comments> call(int postId) => _repository.getCommentsForPost(postId);
}
