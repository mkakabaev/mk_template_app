import 'package:app/di/di.dart';
import 'package:app/features/app/app_ui.dart';

import '../my_route.dart';

@lazySingleton
class BadRoutePageRoute extends MyRoute {
  BadRoutePageRoute()
    : super(
        name: 'BadRoutePageRoute',
        path: '/404',
        builder: (_, state) => BadRoutePage(
          uri: switch (MyRouteExtra.dataOf(state.extra)) {
            final String s => Uri.parse(s),
            final Uri uri => uri,
            _ => state.uri,
          },
        ),
      );

  void go({required Uri uri}) => performGo(data: uri.toString());
}
