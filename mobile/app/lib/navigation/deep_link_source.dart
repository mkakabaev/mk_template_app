import 'package:app_links/app_links.dart';

import 'package:app/di/di.dart';

/// Platform (or test) source of incoming `mk-app://` URIs.
abstract interface class DeepLinkSource() {
  /// Cold-start URI that launched the app, if any.
  Future<Uri?> getInitialLink();

  /// Warm links while the app is already running.
  Stream<Uri> get uriLinkStream;
}

@LazySingleton(as: DeepLinkSource)
class AppLinksDeepLinkSource() implements DeepLinkSource {
  final _appLinks = AppLinks();

  @override
  Future<Uri?> getInitialLink() => _appLinks.getInitialLink();

  @override
  Stream<Uri> get uriLinkStream => _appLinks.uriLinkStream;
}
