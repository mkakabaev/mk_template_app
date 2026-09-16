import 'package:app/di/di.dart';

import '../entities/app_theme_mode.dart';
import '../repositories/settings_repository.dart';

@injectable
class SetThemeModeUseCase {
  final SettingsRepository _repository;

  const SetThemeModeUseCase(this._repository);

  Future<void> call(AppThemeMode mode) => _repository.setThemeMode(mode);
}
