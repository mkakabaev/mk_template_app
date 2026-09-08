import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';

import '../my_route.dart';


@lazySingleton
class LaunchRoute extends MyRoute {
  LaunchRoute() : super(path: '/launch', builder: (_, _) => const LaunchPage());
}
