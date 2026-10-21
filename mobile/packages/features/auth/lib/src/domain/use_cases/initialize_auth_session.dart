import 'package:injectable/injectable.dart';

import '../entities/auth_session_gate.dart';
import '../repositories/auth_repository.dart';

@injectable
class InitializeAuthSessionUseCase {
  final AuthRepository _repository;

  const InitializeAuthSessionUseCase(this._repository);

  Future<void> call(List<AuthSessionGate> establishingGates) => _repository.initialize(establishingGates);
}
