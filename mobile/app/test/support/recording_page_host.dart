import 'package:core/core.dart';

import 'package:app/ui/ui.dart';

class RecordingPageHost implements PageHost {
  final errors = <MyError>[];
  var hideErrorCount = 0;
  var dropFocusCount = 0;
  bool isTopmostValue = true;

  @override
  void showError(MyError error) => errors.add(error);

  @override
  void hideErrors() => hideErrorCount++;

  @override
  bool get isTopmost => isTopmostValue;

  @override
  void dropFocus() => dropFocusCount++;
}
