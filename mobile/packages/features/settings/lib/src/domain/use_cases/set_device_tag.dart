import 'package:injectable/injectable.dart';

import '../repositories/settings_repository.dart';

@injectable
class const SetDeviceTagUseCase(final SettingsRepository _repository) {
  void call(String tag) => _repository.setDeviceTag(tag);
}
