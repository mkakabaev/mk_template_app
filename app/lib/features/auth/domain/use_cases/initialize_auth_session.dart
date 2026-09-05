import 'package:app/di/di.dart';

import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

@injectable
class InitializeAuthSessionUseCase {
  final AuthRepository _repository;

  const InitializeAuthSessionUseCase(this._repository);

  Future<AuthSession> call(List<AuthSessionGate> establishingGates) =>
      _repository.initialize(establishingGates);
}
