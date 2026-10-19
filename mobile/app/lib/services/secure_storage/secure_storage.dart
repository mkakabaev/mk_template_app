import 'package:mk_kit_storage/mk_kit_storage.dart';

import 'package:app/di/di.dart';
import 'package:core/core.dart';

@LazySingleton()
final class SecureStorage extends KeyValueStorage with LoggerObject {
  @override
  String get logName => 'SecureStorage';

  /// [provider] defaults to the platform store. Tests pass a memory provider.
  SecureStorage({@ignoreParam KeyValueStorageProvider? provider})
    : super(provider: provider ?? SecureStorageProvider()) {
    onError = (error, stacktrace) {
      log('SecureStorage error', error: error, stackTrace: stacktrace);
    };
  }
}
