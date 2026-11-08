import 'dart:async';

import 'package:async/async.dart';
import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

import 'error.dart';
import 'result.dart';

sealed class ValueState<T extends Object> extends Equatable {
  const ValueState();

  const factory ValueState.empty() = ValueStateEmpty;
  const factory ValueState.loading(T? value) = ValueStateLoading;
  const factory ValueState.loaded(T value) = ValueStateLoaded;
  const factory ValueState.loadFailed(AppError error, T? value) = ValueStateLoadFailed;

  AppError? get error => null;
  T? get value => null;
  bool get isEmpty => false;
  bool get isLoading => false;
  bool get hasValue => value != null;
  bool get isLoadFailed => false;

  T get requiredValue {
    final current = value;
    if (current == null) {
      throw StateError('Value is not available for this state');
    }
    return current;
  }

  AppError get requiredError {
    final current = error;
    if (current == null) {
      throw StateError('Error is not available for this state');
    }
    return current;
  }

  @override
  List<Object?> get props => [error, value];

  /// Keep the current value (if any) and clear the error.
  ValueState<T> startLoading() => ValueState.loading(value);

  /// Apply a loader [Result], keeping the current value on failure.
  ValueState<T> endLoading(Result<T> result) =>
      result.isError ? ValueState.loadFailed(result.requiredError, value) : ValueState.loaded(result.requiredValue);

  ValueState<T> failLoading(AppError error) => ValueState.loadFailed(error, value);

  ValueState<T> completeLoading(T value) => ValueState.loaded(value);

  @override
  String toString() {
    return switch (this) {
      ValueStateEmpty() => 'ValueState.empty()',
      ValueStateLoading(:final value) => 'ValueState.loading($value)',
      ValueStateLoaded(:final value) => 'ValueState.loaded($value)',
      ValueStateLoadFailed(:final error, :final value) => 'ValueState.loadFailed($error, $value)',
    };
  }
}

class ValueStateEmpty<T extends Object> extends ValueState<T> {
  const ValueStateEmpty();

  @override
  bool get isEmpty => true;
}

class ValueStateLoading<T extends Object> extends ValueState<T> {
  @override
  final T? value;

  const ValueStateLoading(this.value);

  @override
  bool get isLoading => true;
}

class ValueStateLoaded<T extends Object> extends ValueState<T> {
  @override
  final T value;

  const ValueStateLoaded(this.value);
}

class ValueStateLoadFailed<T extends Object> extends ValueState<T> {
  @override
  final T? value;

  @override
  final AppError error;

  @override
  bool get isLoadFailed => true;

  const ValueStateLoadFailed(this.error, this.value);
}

/// Holds a [ValueState] stream with coalesced [reload], optional one-shot [readCache],
/// optional [writeCache], and optional continuous [observeLocal].
///
/// [readCache], [writeCache], and [observeLocal] are separate on purpose:
/// - [readCache] is a one-shot [Future] read during [reload] when there is no value yet.
/// - [writeCache] runs after a successful [fetch] only while that reload is still current
///   (skipped after [reset] / [dispose] / a newer reload), so local side effects stay gated.
/// - [observeLocal] is a continuous local stream; each accepted emission goes through
///   [_applyValue] so loading / failed status is preserved while the value updates.
class ValueStateHost<T extends Object> {
  Completer<ValueState<T>>? _reloadCompleter;
  late final BehaviorSubject<ValueState<T>> _subject;
  StreamSubscription<T>? _observeLocalSubscription;
  var _isDisposed = false;

  /// Remote (or primary) pull that produces a [Result] for [reload]. Prefer no local side effects;
  /// use [writeCache] so persist runs only while the reload is still current.
  final FutureResult<T> Function() fetch;

  /// One-shot cache read while [reload] is already loading and there is no value yet.
  /// A returned value is shown as loading data and kept when [fetch] fails.
  final Future<T?> Function()? readCache;

  /// Persist a successful [fetch] value (e.g. LocalStore). Invoked only when the reload is
  /// still current; skipped after [reset] / [dispose] so late network success cannot rewrite disk.
  final Future<void> Function(T value)? writeCache;

  /// Continuous local updates (e.g. Drift/Hive watch). Accepted emissions call [_applyValue].
  final Stream<T>? observeLocal;

  /// When set, return false to skip an [observeLocal] emission.
  ///
  /// [current] is the host state before applying [value]. Comments/posts can ignore
  /// the initial empty snapshot with
  /// `(value, current) => current.hasValue || value.items.isNotEmpty`.
  final bool Function(T value, ValueState<T> current)? acceptLocal;

  ValueStream<ValueState<T>> get valueStream => _subject.stream;

  bool get isDisposed => _isDisposed;

  ValueStateHost({required this.fetch, this.readCache, this.writeCache, this.observeLocal, this.acceptLocal}) {
    _subject = BehaviorSubject<ValueState<T>>.seeded(
      ValueState<T>.empty(),
      onListen: () {
        if (!_subject.value.hasValue) {
          unawaited(reload());
        }
      },
    );

    _observeLocalSubscription = observeLocal?.listen((value) {
      if (_subject.isClosed) {
        return;
      }
      final accept = acceptLocal;
      if (accept != null && !accept(value, _subject.value)) {
        return;
      }
      _applyValue(value);
    });
  }

  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    _completeReload(ValueState<T>.empty());

    unawaited(_observeLocalSubscription?.cancel());
    _observeLocalSubscription = null;

    if (!_subject.isClosed) {
      unawaited(_subject.close());
    }
  }

  void _completeReload(ValueState<T> value) {
    final inFlight = _reloadCompleter;
    _reloadCompleter = null;
    if (inFlight != null && !inFlight.isCompleted) {
      inFlight.complete(value);
    }
  }

  void reset() {
    if (_subject.isClosed) {
      return;
    }

    final value = ValueState<T>.empty();
    _subject.value = value;
    _completeReload(value);
  }

  void _applyValue(T newValue) {
    if (_subject.isClosed) {
      return;
    }
    final current = _subject.value;
    if (_reloadCompleter != null) {
      _subject.value = ValueState.loading(newValue);
    } else if (current.isLoadFailed) {
      _subject.value = ValueState.loadFailed(current.requiredError, newValue);
    } else {
      _subject.value = ValueState.loaded(newValue);
    }
  }

  /// Force a loaded value without going through [_applyValue] status merge.
  void updateLoaded(T newValue) {
    if (_subject.isClosed) {
      return;
    }
    _subject.value = ValueState.loaded(newValue);
  }

  Future<ValueState<T>> reload() {
    if (_subject.isClosed) {
      return Future.value(ValueState<T>.empty());
    }

    final existingCompleter = _reloadCompleter;
    if (existingCompleter != null) {
      assert(_subject.value is ValueStateLoading);
      return existingCompleter.future;
    }

    final completer = _reloadCompleter = Completer<ValueState<T>>();
    _subject.value = _subject.value.startLoading();
    _runReload(completer);
    return completer.future;
  }

  void _runReload(Completer<ValueState<T>> completer) async {
    bool isCurrent() => identical(_reloadCompleter, completer) && !_subject.isClosed;

    late final ValueState<T> result;

    try {
      final readCache = this.readCache;
      if (readCache != null && !_subject.value.hasValue) {
        final seeded = await readCache();
        if (!isCurrent()) {
          return;
        }
        if (seeded != null && _subject.value.isLoading && !_subject.value.hasValue) {
          _subject.value = ValueState.loading(seeded);
        }
      }

      final r = await fetch();
      if (!isCurrent()) {
        return;
      }

      final writeCache = this.writeCache;
      if (r.isValue && writeCache != null) {
        await writeCache(r.requiredValue);
        if (!isCurrent()) {
          return;
        }
      }

      result = _subject.value.endLoading(r);
    } catch (e, st) {
      if (!isCurrent()) {
        return;
      }
      result = _subject.value.failLoading(AppError.from(e, stackTrace: st));
    }

    if (isCurrent()) {
      _subject.value = result;
      _completeReload(result);
    }
  }
}
