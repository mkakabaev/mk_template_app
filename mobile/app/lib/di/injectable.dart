import 'package:injectable/injectable.dart';

import 'package:auth/injectable.module.dart';
import 'package:comments/injectable.module.dart';
import 'package:posts/injectable.module.dart';
import 'package:reachability/injectable.module.dart';
import 'package:settings/injectable.module.dart';
import 'package:users/injectable.module.dart';

import 'di.dart';
import 'injectable.config.dart';

// Init only. Features import their own di / annotations — not this file.
@InjectableInit(
  ignoreUnregisteredTypes: [],
  externalPackageModulesBefore: [
    ExternalModule(ReachabilityPackageModule),
    ExternalModule(AuthPackageModule),
    ExternalModule(SettingsPackageModule),
    ExternalModule(UsersPackageModule),
    ExternalModule(PostsPackageModule),
    ExternalModule(CommentsPackageModule),
  ],
)
Future<void> configureDependencies() => getIt.init();
