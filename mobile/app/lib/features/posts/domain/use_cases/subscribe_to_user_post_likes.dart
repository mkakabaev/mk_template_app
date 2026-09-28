import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../repositories/posts_repository.dart';

@injectable
class SubscribeToUserPostLikesUseCase {
  final PostsRepository _repository;

  const SubscribeToUserPostLikesUseCase(this._repository);

  void call(UserId userId) => _repository.subscribeToLikes(userId);
}
