import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/sign_in_request.dart';
import '../repositories/auth_repository.dart';

@injectable
class const SignInUseCase(final AuthRepository _repository) {
  FutureResult<void> call(SignInRequest request) => _repository.signIn(request);
}
