import 'package:mk_kit_storage/mk_kit_storage.dart';

import 'package:app/di/di.dart';
import 'package:core/core.dart';

@LazySingleton()
final class PreferencesStorage extends KeyValueStorage with LoggerObject {
  @override
  String get logName => 'PreferencesStorage';

  /// [provider] defaults to the platform preferences store. Tests pass a memory provider.
  PreferencesStorage({@ignoreParam KeyValueStorageProvider? provider})
    : super(provider: provider ?? PreferencesStorageProvider()) {
    onError = (error, stacktrace) {
      log('Preferences storage error', error: error, stackTrace: stacktrace);
    };
  }
}
