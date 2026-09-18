import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'my_go_router.dart';
import 'my_route_extra.dart';
import 'my_route_presentation.dart';
import 'my_transition_page.dart';

export 'my_route_presentation.dart' show MyRoutePresentation, MyRouteTransition;
export 'my_route_extra.dart' show MyRouteExtra;

class MyRoute extends GoRoute {
  final MyRoutePresentation presentation;

  final bool trackAnalytics;

  MyRoute({
    required String name,
    required super.path,
    required GoRouterWidgetBuilder builder,
    super.routes,
    super.redirect,
    this.presentation = const MyRoutePresentation(),
    this.trackAnalytics = true,
  }) : super(
         name: name,
         builder: builder,
         pageBuilder: (context, state) => MyTransitionPage.k11(state, builder(context, state), presentation),
       );

  @override
  String get name => super.name!;

  @protected
  void performGo({
    Map<String, String> pathParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool? fullscreenDialog,
    Object? data,
  }) {
    router.goNamed(
      name,
      pathParameters: pathParameters,
      extra: _extra(transition: transition, fullscreenDialog: fullscreenDialog, data: data),
    );
  }

  @protected
  void performPush({
    Map<String, String> pathParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool? fullscreenDialog,
    Object? data,
  }) {
    router.pushNamed(
      name,
      pathParameters: pathParameters,
      extra: _extra(transition: transition, fullscreenDialog: fullscreenDialog, data: data),
    );
  }

  Object? _extra({MyRouteTransition? transition, bool? fullscreenDialog, Object? data}) {
    if (transition == null && fullscreenDialog == null && data == null) {
      return null;
    }
    return MyRouteExtra(transition: transition, fullscreenDialog: fullscreenDialog, data: data);
  }

  @protected
  MyGoRouter get router => MyGoRouter.instance;
}

///
/// A common way to add direct parameterless go() navigation. Add this mixin to your MyRoute's descendants
///
mixin MyRouteParamlessGo on MyRoute {
  void go({MyRouteTransition? transition, bool? fullscreenDialog}) =>
      performGo(transition: transition, fullscreenDialog: fullscreenDialog);
}
