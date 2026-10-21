import 'package:injectable/injectable.dart';

import '../entities/app_theme_mode.dart';
import '../repositories/settings_repository.dart';

@injectable
class SetThemeModeUseCase {
  final SettingsRepository _repository;

  const SetThemeModeUseCase(this._repository);

  void call(AppThemeMode mode) => _repository.setThemeMode(mode);
}
