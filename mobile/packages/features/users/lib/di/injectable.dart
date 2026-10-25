import 'package:injectable/injectable.dart';

import 'package:auth/auth.dart';
import 'package:backend_client/backend_client.dart';
import 'package:local_store/local_store.dart';

// Kits + auth use cases are registered outside this micro-package.
@InjectableInit.microPackage(ignoreUnregisteredTypes: [ApiClient, LocalStore, ObserveAuthSessionUseCase])
void initMicroPackage() {}
