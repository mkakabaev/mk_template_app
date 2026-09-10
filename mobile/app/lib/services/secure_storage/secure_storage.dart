import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';

@LazySingleton()
final class SecureStorage extends KeyValueStorage with LoggerObject {
  @override
  String get logName => 'SecureStorage';

  SecureStorage() : super(provider: SecureStorageProvider()) {
    onError = (error, stacktrace) {
      log('SecureStorage error', error: error);
    };
  }
}
