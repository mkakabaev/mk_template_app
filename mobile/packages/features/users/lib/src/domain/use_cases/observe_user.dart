import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/user.dart';
import '../entities/user_id.dart';
import '../repositories/users_repository.dart';

@injectable
class ObserveUserUseCase {
  final UsersRepository _repository;

  const ObserveUserUseCase(this._repository);

  ValueStream<ValueState<User>> call(UserId userId) => _repository.user(userId);
}
