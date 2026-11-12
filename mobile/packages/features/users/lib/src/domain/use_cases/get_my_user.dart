import 'package:injectable/injectable.dart';

import '../entities/user.dart';
import '../repositories/users_repository.dart';

@injectable
class const GetMyUserUseCase(final UsersRepository _repository) {
  User? call() => _repository.myUser.value.value;
}
