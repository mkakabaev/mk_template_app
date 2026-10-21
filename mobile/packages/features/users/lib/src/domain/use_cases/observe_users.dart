import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/users.dart';
import '../repositories/users_repository.dart';

@injectable
class ObserveUsersUseCase {
  final UsersRepository _repository;

  const ObserveUsersUseCase(this._repository);

  ValueStream<ValueState<Users>> call() => _repository.users;
}
