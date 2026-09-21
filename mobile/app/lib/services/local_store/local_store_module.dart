import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:app/services/local_store/drift/drift_local_store.dart';
import 'package:app/services/local_store/local_store.dart';

@module
abstract class LocalStoreModule {
  @lazySingleton
  LocalStore localStore(AppConfig config) => switch (config.localStoreEngine) {
    LocalStoreEngine.drift => DriftLocalStore(),
    LocalStoreEngine.hive => throw UnsupportedError('Hive LocalStore is not implemented yet.'),
  };
}
