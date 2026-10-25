/// Built-in page transitions for app routes.
enum NavTransition {
  /// Default transition for iOS and Android (Material Route)
  defaultTransition,
  fade,
  launchFade,
  flip,

  /// vertical slide, same for iOS and Android
  modal,
}

/// Presentation defaults for a route.
class NavPresentation {
  final NavTransition transition;
  final bool fullscreenDialog;

  const NavPresentation({this.transition = .defaultTransition, this.fullscreenDialog = false});

  NavPresentation copyWith({NavTransition? transition, bool? fullscreenDialog}) => NavPresentation(
    transition: transition ?? this.transition,
    fullscreenDialog: fullscreenDialog ?? this.fullscreenDialog,
  );
}
