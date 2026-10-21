import 'package:injectable/injectable.dart';

import '../repositories/settings_repository.dart';

@injectable
class SetDeviceTagUseCase {
  final SettingsRepository _repository;

  const SetDeviceTagUseCase(this._repository);

  void call(String tag) => _repository.setDeviceTag(tag);
}
