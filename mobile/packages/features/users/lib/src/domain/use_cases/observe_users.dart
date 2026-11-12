import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/users.dart';
import '../repositories/users_repository.dart';

@injectable
class const ObserveUsersUseCase(final UsersRepository _repository) {
  ValueStream<ValueState<Users>> call() => _repository.users;
}
