import 'package:core/core.dart';

import '../src/page/page_host.dart';

class RecordingPageHost implements PageHost {
  final errors = <AppError>[];
  var hideErrorCount = 0;
  var dropFocusCount = 0;
  bool isTopmostValue = true;

  @override
  void showError(AppError error, {bool isOffline = false}) => errors.add(error);

  @override
  void hideErrors() => hideErrorCount++;

  @override
  bool get isTopmost => isTopmostValue;

  @override
  void dropFocus() => dropFocusCount++;
}
