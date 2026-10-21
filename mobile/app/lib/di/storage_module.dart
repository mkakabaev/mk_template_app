import 'package:app_storage/app_storage.dart';

import 'package:app/di/di.dart';

@module
abstract class StorageModule {
  @lazySingleton
  SecureStorage secureStorage() => SecureStorage();

  @lazySingleton
  PreferencesStorage preferencesStorage() => PreferencesStorage();
}
