import 'package:mk_kit_storage/mk_kit_storage.dart';

import 'package:core/core.dart';

final class PreferencesStorage extends KeyValueStorage with LoggerObject {
  @override
  Tags get logTags => const Tags('PreferencesStorage');

  /// [provider] defaults to the platform preferences store. Tests pass a memory provider.
  PreferencesStorage({KeyValueStorageProvider? provider}) : super(provider: provider ?? PreferencesStorageProvider()) {
    onError = (error, stacktrace) {
      log('PreferencesStorage error', error: error, stackTrace: stacktrace);
    };
  }
}
