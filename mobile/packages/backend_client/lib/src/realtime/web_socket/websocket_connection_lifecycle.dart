import 'dart:async';
import 'dart:math';

/// Schedules reconnect / auth-retry with backoff and debounces app resume.
///
/// Does not own the socket — callers perform open/close. [hasSession] is
/// consulted when a scheduled action fires.
///
/// Resume always reopens while a session exists: a socket can still look ready
/// after a silent network drop (half-open / zombie TCP).
class WebSocketConnectionLifecycle {
  static const maxBackoff = Duration(seconds: 30);
  static const initialBackoff = Duration(seconds: 1);
  static const resumeDebounce = Duration(milliseconds: 400);

  final bool Function() hasSession;
  final void Function() onOpen;
  final Random _random;

  Timer? _timer;
  Timer? _resumeTimer;
  var _attempt = 0;
  var _generation = 0;

  WebSocketConnectionLifecycle({required this.hasSession, required this.onOpen, Random? random})
    : _random = random ?? Random();

  void dispose() {
    _generation++;
    cancelScheduled();
    _resumeTimer?.cancel();
    _resumeTimer = null;
  }

  /// Cancels pending work and returns a generation stamp for the new open attempt.
  int bumpGeneration() {
    cancelScheduled();
    return ++_generation;
  }

  bool isCurrent(int generation) => generation == _generation;

  /// [isCurrent] and [hasSession] — drop work after sign-out or a newer open.
  bool isActive(int generation) => isCurrent(generation) && hasSession();

  void resetBackoff() {
    _attempt = 0;
  }

  void cancelScheduled() {
    _timer?.cancel();
    _timer = null;
  }

  void scheduleReconnect() => _schedule(onOpen);

  void schedule(void Function() action) => _schedule(action);

  void onAppResumed() {
    if (!hasSession()) {
      return;
    }
    _resumeTimer?.cancel();
    _resumeTimer = Timer(resumeDebounce, () {
      _resumeTimer = null;
      if (!hasSession()) {
        return;
      }
      onOpen();
    });
  }

  void _schedule(void Function() action) {
    cancelScheduled();

    if (!hasSession()) {
      return;
    }

    final delay = _nextDelay();
    _attempt += 1;
    _timer = Timer(delay, () {
      _timer = null;
      if (!hasSession()) {
        return;
      }
      action();
    });
  }

  Duration _nextDelay() {
    final shift = min(_attempt, 5);
    final seconds = min(maxBackoff.inSeconds, initialBackoff.inSeconds * (1 << shift));
    final jitterMs = _random.nextInt(250);
    return Duration(milliseconds: seconds * 1000 + jitterMs);
  }
}
