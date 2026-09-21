import 'package:core/core.dart';

import 'package:app/di/di.dart';

import '../entities/posts.dart';
import '../repositories/posts_repository.dart';

@injectable
class ObserveMyPostsUseCase {
  final PostsRepository _repository;

  const ObserveMyPostsUseCase(this._repository);

  ValueStream<ValueState<Posts>> call() {
    final result = _repository.myPosts;
    if (result.value is ValueStateEmpty) {
      final _ = _repository.reloadMyPosts();
    }
    return result;
  }
}
