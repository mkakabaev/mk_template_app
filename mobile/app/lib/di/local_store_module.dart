import 'package:app_runtime/app_runtime.dart';
import 'package:injectable/injectable.dart';

import 'package:app/app_config.dart';
import 'package:local_store/local_store.dart';

@module
abstract class LocalStoreModule() {
  @lazySingleton
  LocalStore localStore(AppConfig config, AppRuntime runtime) => switch (config.localStoreEngine) {
    .drift => DriftLocalStore(documentsDirectoryPath: runtime.documentsDirectoryPath),
    .hive => HiveLocalStore(documentsDirectoryPath: runtime.documentsDirectoryPath),
  };
}
