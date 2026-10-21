import 'package:injectable/injectable.dart';

import 'package:users/users.dart';

import '../repositories/posts_repository.dart';

@injectable
class UnsubscribeFromUserPostLikesUseCase {
  final PostsRepository _repository;

  const UnsubscribeFromUserPostLikesUseCase(this._repository);

  void call(UserId userId) => _repository.unsubscribeFromLikes(userId);
}
