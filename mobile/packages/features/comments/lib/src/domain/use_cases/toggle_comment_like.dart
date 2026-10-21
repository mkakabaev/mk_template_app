import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/comment_id.dart';
import '../repositories/comments_repository.dart';

@injectable
class ToggleCommentLikeUseCase {
  final CommentsRepository _repository;

  const ToggleCommentLikeUseCase(this._repository);

  FutureResult<void> call(CommentId commentId) => _repository.toggleLike(commentId);
}
