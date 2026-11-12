import 'package:app/di/di.dart';

import '../repositories/app_bootstrap_repository.dart';

@injectable
class const WaitForAppBootstrapUseCase(final AppBootstrapRepository _repository) {
  Future<void> call() => _repository.established;
}
