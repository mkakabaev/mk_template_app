import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/users.dart';
import '../repositories/users_repository.dart';

@injectable
class const ReloadUsersUseCase(final UsersRepository _repository) {
  Future<ValueState<Users>> call() => _repository.reloadUsers();
}
