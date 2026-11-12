import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class const SignOutUseCase(final AuthRepository _repository) {
  Future<void> call() => _repository.signOut();
}
