import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/post_id.dart';
import '../repositories/posts_repository.dart';

@injectable
class const TogglePostLikeUseCase(final PostsRepository _repository) {
  FutureResult<void> call(PostId postId) => _repository.toggleLike(postId);
}
