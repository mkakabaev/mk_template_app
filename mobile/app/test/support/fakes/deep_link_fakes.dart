import 'dart:async';

import 'package:app/navigation/deep_link_source.dart';

/// Controllable [DeepLinkSource] for widget / unit tests (no AppLinks plugin).
class FakeDeepLinkSource implements DeepLinkSource {
  FakeDeepLinkSource({Uri? initialLink, StreamController<Uri>? controller})
    : _initialLink = initialLink,
      _controller = controller ?? StreamController<Uri>.broadcast();

  Uri? _initialLink;
  final StreamController<Uri> _controller;

  /// Emits a warm link to listeners after [DeepLinks.start].
  void emit(Uri uri) => _controller.add(uri);

  set initialLink(Uri? value) => _initialLink = value;

  @override
  Future<Uri?> getInitialLink() async => _initialLink;

  @override
  Stream<Uri> get uriLinkStream => _controller.stream;

  Future<void> dispose() => _controller.close();
}
