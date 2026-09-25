import 'package:app/app_config.dart';

final testAppConfig = AppConfig.fromFlavor(Flavor.dev)..copyWith(title: 'test', apiBaseUrl: 'http://test.invalid');
