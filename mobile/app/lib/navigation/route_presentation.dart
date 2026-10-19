/// Built-in page transitions for [MyTransitionPage].
enum AppRouteTransition { defaultTransition, fade, flip }

/// Presentation defaults for a route (also used when redirects cannot pass [MyRouteExtra]).
class AppRoutePresentation {
  final AppRouteTransition transition;
  final bool fullscreenDialog;

  const AppRoutePresentation({this.transition = AppRouteTransition.defaultTransition, this.fullscreenDialog = false});

  AppRoutePresentation copyWith({AppRouteTransition? transition, bool? fullscreenDialog}) => AppRoutePresentation(
    transition: transition ?? this.transition,
    fullscreenDialog: fullscreenDialog ?? this.fullscreenDialog,
  );
}
