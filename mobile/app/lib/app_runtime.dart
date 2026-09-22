import 'package:path_provider/path_provider.dart';

import 'package:app/di/di.dart';

/// Process runtime facts resolved once at process kickoff (paths, etc.).
///
/// Distinct from [AppConfig], which is build-time flavor configuration.
/// Call [initialize] from `main` before resolving services that need paths.
@LazySingleton()
class AppRuntime {
  var _isInitialized = false;

  /// Application documents directory path
  late final String documentsDirectoryPath;

  Future<void> initialize() async {
    if (_isInitialized) {
      assert(false, 'AppRuntime has already been initialized');
      return;
    }

    _isInitialized = true;
     documentsDirectoryPath = (await getApplicationDocumentsDirectory()).path;
  }
}
