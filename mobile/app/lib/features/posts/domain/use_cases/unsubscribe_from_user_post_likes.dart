import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../repositories/posts_repository.dart';

@injectable
class UnsubscribeFromUserPostLikesUseCase {
  final PostsRepository _repository;

  const UnsubscribeFromUserPostLikesUseCase(this._repository);

  void call(UserId userId) => _repository.unsubscribeFromLikes(userId);
}
