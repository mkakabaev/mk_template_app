import 'package:core/core.dart';
import 'package:app/di/di.dart';
import 'package:mk_kit/mk_kit.dart';

@LazySingleton()
final class SecureStorage extends KeyValueStorage with LoggerObject {
  SecureStorage() : super(provider: SecureStorageProvider()) {
    onError = (error, stacktrace) {
      log('SecureStorage error', error: error);
    };
  }
}
