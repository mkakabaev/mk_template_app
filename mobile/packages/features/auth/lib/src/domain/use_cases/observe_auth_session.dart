import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

@injectable
class const ObserveAuthSessionUseCase(final AuthRepository _repository) {
  ValueStream<AuthSession> call() => _repository.authSession;
}
