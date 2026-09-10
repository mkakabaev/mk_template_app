import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'my_route_extra.dart';

class MyGoRouter extends GoRouter {
  static MyGoRouter? _instance;
  static MyGoRouter get instance => _instance!;

  MyGoRouter._({
    required List<RouteBase> routes,
    super.initialLocation,
    super.debugLogDiagnostics,
    super.onException,
    super.refreshListenable,
    GoRouterRedirect? redirect,
  }) : super.routingConfig(
         routingConfig: ValueNotifier(
           RoutingConfig(routes: routes, redirect: redirect ?? (_, _) => null, redirectLimit: 5),
         ),
         extraCodec: const MyRouteExtraCodec(),
         // Deep links are handled by [DeepLinks] after launch, not as the initial route.
         overridePlatformDefaultLocation: true,
       ) {
    _instance = this;
  }

  /// Builds the app (or test) router and installs it as [instance].
  factory MyGoRouter.createApp({
    required List<RouteBase> routes,
    required String initialLocation,
    bool debugLogDiagnostics = false,
    GoExceptionHandler? onException,
    Listenable? refreshListenable,
    GoRouterRedirect? redirect,
  }) {
    return MyGoRouter._(
      routes: routes,
      initialLocation: initialLocation,
      debugLogDiagnostics: debugLogDiagnostics,
      onException: onException,
      refreshListenable: refreshListenable,
      redirect: redirect,
    );
  }

  /// Clears the installed router so tests can create a fresh instance.
  @visibleForTesting
  static void debugReset() {
    _instance = null;
  }
}
