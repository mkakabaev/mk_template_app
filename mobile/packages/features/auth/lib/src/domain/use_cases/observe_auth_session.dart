import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

@injectable
class ObserveAuthSessionUseCase {
  final AuthRepository _repository;

  const ObserveAuthSessionUseCase(this._repository);

  ValueStream<AuthSession> call() => _repository.authSession;
}
