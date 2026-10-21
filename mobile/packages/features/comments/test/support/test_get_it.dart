import 'package:comments/di.dart';

/// Clears the process-wide container. Call from `setUp` and `tearDown` so a
/// test cannot leak registrations into the next one.
Future<void> resetTestGetIt() => getIt.reset();
