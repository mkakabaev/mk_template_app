import 'package:app/navigation/my_route.dart';

/// Records [MyRoute.performGo] and [MyRoute.performPush] without a router.
///
/// Mix onto a concrete route. Typed `go` / `push` methods already funnel through
/// those two, so the subclass does not override them.
mixin RecordingNavigation on MyRoute {
  final goes = <RecordedNavigation>[];
  final pushes = <RecordedNavigation>[];

  int get goCount => goes.length;
  MyRouteTransition? get lastTransition => goes.lastOrNull?.transition;

  @override
  void performGo({
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool? fullscreenDialog,
    Object? data,
  }) {
    goes.add(
      RecordedNavigation(
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        transition: transition,
        fullscreenDialog: fullscreenDialog,
        data: data,
      ),
    );
  }

  @override
  void performPush({
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    MyRouteTransition? transition,
    bool? fullscreenDialog,
    Object? data,
  }) {
    pushes.add(
      RecordedNavigation(
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        transition: transition,
        fullscreenDialog: fullscreenDialog,
        data: data,
      ),
    );
  }
}

class RecordedNavigation {
  final Map<String, String> pathParameters;
  final Map<String, String> queryParameters;
  final MyRouteTransition? transition;
  final bool? fullscreenDialog;
  final Object? data;

  const RecordedNavigation({
    this.pathParameters = const <String, String>{},
    this.queryParameters = const <String, String>{},
    this.transition,
    this.fullscreenDialog,
    this.data,
  });
}
