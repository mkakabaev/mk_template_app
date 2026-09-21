import 'package:core/core.dart';
import 'package:app/di/di.dart';

import '../repositories/auth_repository.dart';
import '../entities/auth_session.dart';

@injectable
class ObserveAuthSessionUseCase {
  final AuthRepository _repository;

  const ObserveAuthSessionUseCase(this._repository);

  ValueStream<AuthSession> call() => _repository.authSession;
}
