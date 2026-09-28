import 'package:core/core.dart';

import 'package:app/di/di.dart';

import '../entities/users.dart';
import '../repositories/users_repository.dart';

@injectable
class ReloadUsersUseCase {
  final UsersRepository _repository;

  const ReloadUsersUseCase(this._repository);

  Future<ValueState<Users>> call() => _repository.reloadUsers();
}
