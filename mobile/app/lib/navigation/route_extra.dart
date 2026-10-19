import 'dart:convert';

import 'route_presentation.dart';

/// GoRouter `state.extra` payload: optional presentation overrides + optional data.
///
/// Null [transition] / [fullscreenDialog] mean "keep the route's [AppRoutePresentation]".
class RouteExtra {
  final AppRouteTransition? transition;
  final bool? fullscreenDialog;
  final Object? data;

  const RouteExtra({this.transition, this.fullscreenDialog, this.data});

  static RouteExtra? from(Object? extra) => extra is RouteExtra ? extra : null;
}

/// Stub codec so GoRouter does not warn about complex [RouteExtra] extras.
///
/// Serialization is a no-op; extras are in-memory only.
final class RouteExtraCodec extends Codec<Object?, Object?> {
  const RouteExtraCodec();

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
