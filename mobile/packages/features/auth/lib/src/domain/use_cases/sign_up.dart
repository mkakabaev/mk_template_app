import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/sign_up_request.dart';
import '../repositories/auth_repository.dart';

@injectable
class const SignUpUseCase(final AuthRepository _repository) {
  FutureResult<void> call(SignUpRequest request) => _repository.signUp(request);
}
