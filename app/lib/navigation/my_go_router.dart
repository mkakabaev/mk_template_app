import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'my_transition_page.dart';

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

  /// Clears the installed router and transition stash so tests can create a fresh instance.
  @visibleForTesting
  static void debugReset() {
    _instance = null;
    MyTransitionPage.resetContext();
  }

  @override
  void go(String location, {Object? extra}) {
    MyTransitionPage.resetContext();
    super.go(location, extra: extra);
  }

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) {
    MyTransitionPage.resetContext();
    return super.push(location, extra: extra);
  }

  @override
  Future<T?> pushReplacement<T extends Object?>(String location, {Object? extra}) {
    MyTransitionPage.resetContext();
    return super.pushReplacement(location, extra: extra);
  }

  @override
  Future<T?> replace<T>(String location, {Object? extra}) {
    MyTransitionPage.resetContext();
    return super.replace(location, extra: extra);
  }
}
