import 'package:local_store/local_store.dart';

import 'package:app/app_config.dart';
import 'package:app/app_runtime.dart';
import 'package:app/di/di.dart';

@module
abstract class LocalStoreModule {
  @lazySingleton
  LocalStore localStore(AppConfig config, AppRuntime runtime) => switch (config.localStoreEngine) {
    .drift => DriftLocalStore(documentsDirectoryPath: runtime.documentsDirectoryPath),
    .hive => HiveLocalStore(documentsDirectoryPath: runtime.documentsDirectoryPath),
  };
}
