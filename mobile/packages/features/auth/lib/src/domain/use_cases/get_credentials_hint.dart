import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/credentials_hint.dart';
import '../repositories/auth_repository.dart';

@injectable
class const GetCredentialsHintUseCase(final AuthRepository _repository) {
  FutureResult<CredentialsHint> call() => _repository.getCredentialsHint();
}
