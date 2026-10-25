import 'package:injectable/injectable.dart';

import 'package:backend_client/backend_client.dart';
import 'package:local_store/local_store.dart';
import 'package:users/users.dart';

// Kits + users use cases are registered outside this micro-package.
@InjectableInit.microPackage(ignoreUnregisteredTypes: [ApiClient, LocalStore, RealtimeClient, ObserveMyUserUseCase])
void initMicroPackage() {}
