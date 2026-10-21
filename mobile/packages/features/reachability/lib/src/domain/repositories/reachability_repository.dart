import 'package:core/core.dart';

import '../entities/reachability.dart';

abstract interface class ReachabilityRepository {
  ValueStream<Reachability> observe();

  /// Completes once [observe] reflects the service's first status.
  Future<void> get ready;
}
