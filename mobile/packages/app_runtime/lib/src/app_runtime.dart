import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'package:core/core.dart';

/// Process runtime facts and host signals for this run (paths, app resume).
///
/// Distinct from build-time flavor configuration. Call [initialize] from `main`
/// before resolving services that need paths. Kits listen to [resumed] instead of
/// observing [WidgetsBinding] themselves.
class AppRuntime with WidgetsBindingObserver {
  final _resumed = PublishSubject<void>();
  final bool _observeLifecycle;
  var _isInitialized = false;

  /// Application documents directory path.
  late final String documentsDirectoryPath;

  /// Fires each time the app becomes [AppLifecycleState.resumed].
  Stream<void> get resumed => _resumed.stream;

  AppRuntime() : _observeLifecycle = true;

  @visibleForTesting
  AppRuntime.forTest({required this.documentsDirectoryPath}) : _observeLifecycle = false, _isInitialized = true;

  @visibleForTesting
  Future<void> dispose() async {
    if (_observeLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
    }
    await _resumed.close();
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      assert(false, 'AppRuntime has already been initialized');
      return;
    }

    _isInitialized = true;
    documentsDirectoryPath = (await getApplicationDocumentsDirectory()).path;
    if (_observeLifecycle) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != .resumed) {
      return;
    }
    _resumed.add(null);
  }
}
