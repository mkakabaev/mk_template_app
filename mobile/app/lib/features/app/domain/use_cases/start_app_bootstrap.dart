import 'package:app/di/di.dart';

import '../repositories/app_bootstrap_repository.dart';

@injectable
class const StartAppBootstrapUseCase(final AppBootstrapRepository _repository) {
  void call() => _repository.start();
}
