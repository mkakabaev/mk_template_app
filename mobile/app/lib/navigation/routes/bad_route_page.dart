import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';

import '../my_route.dart';

@lazySingleton
class BadRoutePageRoute extends MyRoute {
  BadRoutePageRoute()
    : super(
        name: 'BadRoutePageRoute',
        path: '/404',
        builder: (_, state) => BadRoutePage(uri: MyRouteExtra.from(state.extra)?.data as Uri? ?? state.uri),
      );

  void go({required Uri uri}) => performGo(data: uri);
}
