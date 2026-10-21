import 'package:core/core.dart';

abstract interface class ReachabilityDataSource {
  /// Whether any network interface is up.
  ValueStream<bool> get status;

  /// Transitions of [status] after it has a value.
  ///
  /// Does not replay the current [status]. `true` is online.
  Stream<bool> get changes;

  /// Completes once [status] has its first value.
  Future<void> get ready;
}
