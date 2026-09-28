import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../entities/posts.dart';
import '../repositories/posts_repository.dart';

@injectable
class ObservePostsForUserUseCase {
  final PostsRepository _repository;

  const ObservePostsForUserUseCase(this._repository);

  ValueStream<ValueState<Posts>> call(UserId userId) {
    final result = _repository.postsForUser(userId);
    if (result.value is ValueStateEmpty) {
      final _ = _repository.reloadPostsForUser(userId);
    }
    return result;
  }
}
