import 'package:core/core.dart';
import 'package:app/di/di.dart';

import '../entities/user.dart';
import '../repositories/users_repository.dart';

@injectable
class ReloadMyUserUseCase {
  final UsersRepository _repository;

  const ReloadMyUserUseCase(this._repository);

  Future<ValueState<User>> call() => _repository.reloadMyUser();
}
