import 'package:core/core.dart';
import 'package:app/di/di.dart';

import '../entities/user.dart';
import '../repositories/users_repository.dart';

@injectable
class ObserveMyUserUseCase {
  final UsersRepository _repository;

  const ObserveMyUserUseCase(this._repository);

  ValueStream<ValueState<User>> call() => _repository.myUser;
}
