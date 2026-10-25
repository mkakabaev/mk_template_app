import 'package:injectable/injectable.dart';

import 'package:app_storage/app_storage.dart';
import 'package:backend_client/backend_client.dart';

// Kits are registered in the app composition root.
@InjectableInit.microPackage(ignoreUnregisteredTypes: [PreferencesStorage, ClientDeviceTag])
void initMicroPackage() {}
