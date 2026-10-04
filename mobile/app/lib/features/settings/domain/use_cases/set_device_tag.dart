import 'package:app/di/di.dart';

import '../repositories/settings_repository.dart';

@injectable
class SetDeviceTagUseCase {
  final SettingsRepository _repository;

  const SetDeviceTagUseCase(this._repository);

  Future<void> call(String tag) => _repository.setDeviceTag(tag);
}
