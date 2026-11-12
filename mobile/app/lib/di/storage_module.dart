import 'package:injectable/injectable.dart';

import 'package:app_storage/app_storage.dart';

@module
abstract class StorageModule() {
  @lazySingleton
  SecureStorage secureStorage() => SecureStorage();

  @lazySingleton
  PreferencesStorage preferencesStorage() => PreferencesStorage();
}
