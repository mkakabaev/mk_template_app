import 'package:app/app_config.dart';
import 'package:app/app_runtime.dart';
import 'package:app/di/di.dart';
import 'package:app/services/local_store/drift/drift_local_store.dart';
import 'package:app/services/local_store/hive/hive_local_store.dart';
import 'package:app/services/local_store/local_store.dart';

@module
abstract class LocalStoreModule {
  @lazySingleton
  LocalStore localStore(AppConfig config, AppRuntime runtime) => switch (config.localStoreEngine) {
    .drift => DriftLocalStore(appRuntime: runtime),
    .hive => HiveLocalStore(appRuntime: runtime),
  };
}
