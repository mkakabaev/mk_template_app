import 'package:app/app_config.dart';
import 'package:app/services/local_store/local_store.dart';

const testAppConfig = AppConfig(
  flavor: Flavor.dev,
  title: 'test',
  apiBaseUrl: 'http://test.invalid',
  localStoreEngine: LocalStoreEngine.drift,
  riverpodPages: false,
);
