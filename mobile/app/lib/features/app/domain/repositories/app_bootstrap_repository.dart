abstract interface class AppBootstrapRepository() {
  /// Begins auth establish. Idempotent; call once from process entry.
  void start();

  /// Completes when [start] has finished establish work.
  Future<void> get established;
}
