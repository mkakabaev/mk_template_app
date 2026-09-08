import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'my_go_router.dart';
import 'my_transition_page.dart';

export 'my_transition_page.dart' show MyRouteTransition;

class MyRoute extends GoRoute {
  final MyRouteTransition? redirectTransition;
  MyRoute({
    required super.path,
    required GoRouterWidgetBuilder builder,
    super.routes,
    super.redirect,
    this.redirectTransition,
  }) : super(builder: builder, pageBuilder: (context, state) => MyTransitionPage(state, builder(context, state)));

  @override
  String get name => '$runtimeType';

  @override
  GoRouterRedirect? get redirect {
    return (super.redirect == null) ? null : _redirectWithTransition;
  }

  Future<String?> _redirectWithTransition(BuildContext context, GoRouterState state) async {
    final r = super.redirect?.call(context, state);
    final location = r is Future<String?> ? await r : r;
    if (location != null && redirectTransition != null) {
      MyTransitionPage.prepareContext(transition: redirectTransition);
    }
    return location;
  }

  ///
  /// Make this protected to endorse strong typing go*() methods in descendants
  ///
  @protected
  void performGo({
    Map<String, String> pathParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool fullscreenDialog = false,
    Object? extra,
  }) {
    MyTransitionPage.prepareContext(transition: transition, fullscreenDialog: fullscreenDialog);
    router.goNamed(name, pathParameters: pathParameters, extra: extra);
  }

  @protected
  void performPush({
    Map<String, String> pathParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool fullscreenDialog = false,
    Object? extra,
  }) {
    MyTransitionPage.prepareContext(transition: transition, fullscreenDialog: fullscreenDialog);
    router.pushNamed(name, pathParameters: pathParameters, extra: extra);
  }

  @protected
  MyGoRouter get router => MyGoRouter.instance;
}

///
/// A common way to add direct parameterless go() navigation. Add this mixin to your MyRoute's descendants
///
mixin MyRouteParamlessGo on MyRoute {
  void go({MyRouteTransition? transition, bool fullscreenDialog = false}) =>
      performGo(transition: transition, fullscreenDialog: fullscreenDialog);
}
