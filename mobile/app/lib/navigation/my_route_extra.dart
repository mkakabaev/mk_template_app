import 'dart:convert';

import 'my_route_presentation.dart';

/// GoRouter `state.extra` payload: optional presentation overrides + optional data.
///
/// Null [transition] / [fullscreenDialog] mean "keep the route's [MyRoutePresentation]".
class MyRouteExtra {
  final MyRouteTransition? transition;
  final bool? fullscreenDialog;
  final Object? data;

  const MyRouteExtra({this.transition, this.fullscreenDialog, this.data});

  static MyRouteExtra? from(Object? extra) => extra is MyRouteExtra ? extra : null;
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
