import 'package:injectable/injectable.dart';

import '../repositories/settings_repository.dart';

@injectable
class InitializeSettingsUseCase {
  final SettingsRepository _repository;

  const InitializeSettingsUseCase(this._repository);

  Future<void> call() => _repository.initialize();
}
