import 'package:app/di/di.dart';

import '../repositories/auth_repository.dart';
import '../entities/auth_session.dart';

@injectable
class GetAuthSessionUseCase {
  final AuthRepository _repository;

  const GetAuthSessionUseCase(this._repository);

  Stream<AuthSession> call() => _repository.authSession;
}
