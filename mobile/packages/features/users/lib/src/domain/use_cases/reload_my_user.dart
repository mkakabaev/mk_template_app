import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/user.dart';
import '../repositories/users_repository.dart';

@injectable
class const ReloadMyUserUseCase(final UsersRepository _repository) {
  Future<ValueState<User>> call() => _repository.reloadMyUser();
}
