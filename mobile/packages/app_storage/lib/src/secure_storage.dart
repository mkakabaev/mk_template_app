import 'package:mk_kit_storage/mk_kit_storage.dart';

import 'package:core/core.dart';

final class SecureStorage extends KeyValueStorage with LoggerObject {
  @override
  Tags get logTags => const Tags('SecureStorage');

  /// [provider] defaults to the platform store. Tests pass a memory provider.
  SecureStorage({KeyValueStorageProvider? provider}) : super(provider: provider ?? SecureStorageProvider()) {
    onError = (error, stacktrace) {
      log('SecureStorage error', error: error, stackTrace: stacktrace);
    };
  }
}
