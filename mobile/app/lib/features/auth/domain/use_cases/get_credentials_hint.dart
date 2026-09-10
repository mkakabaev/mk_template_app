import 'package:core/core.dart';
import 'package:app/di/di.dart';

import '../entities/credentials_hint.dart';
import '../repositories/auth_repository.dart';

@injectable
class GetCredentialsHintUseCase {
  final AuthRepository _repository;

  const GetCredentialsHintUseCase(this._repository);

  FutureResult<CredentialsHint?> call() => _repository.getCredentialsHint();
}
