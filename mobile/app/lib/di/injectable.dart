import 'package:injectable/injectable.dart';

import 'package:auth/di/injectable.module.dart';
import 'package:comments/di/injectable.module.dart';
import 'package:posts/di/injectable.module.dart';
import 'package:reachability/di/injectable.module.dart';
import 'package:settings/di/injectable.module.dart';
import 'package:users/di/injectable.module.dart';

import 'di.dart';
import 'injectable.config.dart';

// Init only. Features import their own di / annotations — not this file.
@InjectableInit(
  ignoreUnregisteredTypes: [],
  externalPackageModulesBefore: [
    ExternalModule(ReachabilityPackageModule),
    ExternalModule(AuthPackageModule),
    ExternalModule(UsersPackageModule),
    ExternalModule(PostsPackageModule),
    ExternalModule(CommentsPackageModule),
  ],
  // After app kit modules: Settings @preResolve needs PreferencesStorage + ClientDeviceTag.
  externalPackageModulesAfter: [ExternalModule(SettingsPackageModule)],
)
Future<void> configureDependencies() => getIt.init();
