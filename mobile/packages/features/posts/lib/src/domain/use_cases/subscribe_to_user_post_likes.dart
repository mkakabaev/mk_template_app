import 'package:injectable/injectable.dart';

import 'package:users/users.dart';

import '../repositories/posts_repository.dart';

@injectable
class const SubscribeToUserPostLikesUseCase(final PostsRepository _repository) {
  void call(UserId userId) => _repository.subscribeToLikes(userId);
}
