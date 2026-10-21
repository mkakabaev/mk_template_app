import 'package:injectable/injectable.dart';

import 'package:core/core.dart';
import 'package:users/users.dart';

import '../entities/posts.dart';
import '../repositories/posts_repository.dart';

@injectable
class ReloadPostsForUserUseCase {
  final PostsRepository _repository;

  const ReloadPostsForUserUseCase(this._repository);

  Future<ValueState<Posts>> call(UserId userId) => _repository.reloadPostsForUser(userId);
}
