import 'package:app/di/di.dart';

import '../repositories/app_bootstrap_repository.dart';

@injectable
class WaitForAppBootstrapUseCase {
  final AppBootstrapRepository _repository;

  const WaitForAppBootstrapUseCase(this._repository);

  Future<void> call() => _repository.established;
}
