import 'dart:convert';

/// Built-in page transitions for [MyTransitionPage].
enum MyRouteTransition { defaultTransition, fade, flip }

/// Presentation defaults for a route (also used when redirects cannot pass [MyRouteExtra]).
class MyRoutePresentation {
  final MyRouteTransition transition;
  final bool fullscreenDialog;

  const MyRoutePresentation({this.transition = MyRouteTransition.defaultTransition, this.fullscreenDialog = false});
}

/// GoRouter `state.extra` payload: optional presentation overrides + optional data.
///
/// Null [transition] / [fullscreenDialog] mean "keep the route's [MyRoutePresentation]".
class MyRouteExtra {
  final MyRouteTransition? transition;
  final bool? fullscreenDialog;
  final Object? data;

  const MyRouteExtra({this.transition, this.fullscreenDialog, this.data});

  static MyRouteExtra? from(Object? extra) => switch (extra) {
    final MyRouteExtra e => e,
    null => null,
    final Object _ => null,
  };

  /// Payload for the page builder (`Uri`, DTOs, …).
  static Object? dataOf(Object? extra) => switch (extra) {
    null => null,
    final MyRouteExtra e => e.data,
    final Object o => o,
  };
}

/// Stub codec so GoRouter does not warn about complex [MyRouteExtra] extras.
///
/// Serialization is a no-op; extras are in-memory only.
final class MyRouteExtraCodec extends Codec<Object?, Object?> {
  const MyRouteExtraCodec();

  @override
  Converter<Object?, Object?> get decoder => const _NoOpExtraConverter();

  @override
  Converter<Object?, Object?> get encoder => const _NoOpExtraConverter();
}

final class _NoOpExtraConverter extends Converter<Object?, Object?> {
  const _NoOpExtraConverter();

  @override
  Object? convert(Object? input) => null;
}
