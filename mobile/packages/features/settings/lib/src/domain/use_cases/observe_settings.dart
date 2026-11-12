import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

@injectable
class const ObserveSettingsUseCase(final SettingsRepository _repository) {
  ValueStream<AppSettings> call() => _repository.settings;
}
