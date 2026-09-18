/// Built-in page transitions for [MyTransitionPage].
enum MyRouteTransition { defaultTransition, fade, flip }

/// Presentation defaults for a route (also used when redirects cannot pass [MyRouteExtra]).
class MyRoutePresentation {
  final MyRouteTransition transition;
  final bool fullscreenDialog;

  const MyRoutePresentation({this.transition = MyRouteTransition.defaultTransition, this.fullscreenDialog = false});

  MyRoutePresentation copyWith({MyRouteTransition? transition, bool? fullscreenDialog}) => MyRoutePresentation(
    transition: transition ?? this.transition,
    fullscreenDialog: fullscreenDialog ?? this.fullscreenDialog,
  );
}
