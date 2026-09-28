import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../entities/posts.dart';
import '../repositories/posts_repository.dart';

@injectable
class ReloadPostsForUserUseCase {
  final PostsRepository _repository;

  const ReloadPostsForUserUseCase(this._repository);

  Future<ValueState<Posts>> call(UserId userId) => _repository.reloadPostsForUser(userId);
}
