import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import 'reachability_data_source.dart';

typedef ConnectivityResults = List<ConnectivityResult>;

@LazySingleton(as: ReachabilityDataSource)
class ReachabilityDataSourceImpl implements ReachabilityDataSource {
  final BehaviorSubject<bool> _status = BehaviorSubject();
  final PublishSubject<bool> _changes = PublishSubject();
  final Stream<ConnectivityResults> _connectivityChanges;
  final Future<ConnectivityResults> Function() _checkConnectivity;
  final _ready = Completer<void>();
  StreamSubscription<ConnectivityResults>? _subscription;
  var _streamReported = false;
  var _disposed = false;

  @override
  ValueStream<bool> get status => _status;

  @override
  Stream<bool> get changes => _changes;

  @override
  Future<void> get ready => _ready.future;

  ReachabilityDataSourceImpl._({
    required Stream<ConnectivityResults> connectivityChanges,
    required Future<ConnectivityResults> Function() checkConnectivity,
  }) : _connectivityChanges = connectivityChanges,
       _checkConnectivity = checkConnectivity {
    _subscription = _connectivityChanges.listen(_onConnectivity);
    unawaited(_readCurrent());
  }

  factory ReachabilityDataSourceImpl() {
    final connectivity = Connectivity();
    return ReachabilityDataSourceImpl._(
      connectivityChanges: connectivity.onConnectivityChanged,
      checkConnectivity: connectivity.checkConnectivity,
    );
  }

  @visibleForTesting
  ReachabilityDataSourceImpl.forTest({
    required Stream<ConnectivityResults> connectivityChanges,
    required Future<ConnectivityResults> Function() checkConnectivity,
  }) : this._(connectivityChanges: connectivityChanges, checkConnectivity: checkConnectivity);

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _completeReady();
    unawaited(_subscription?.cancel());
    unawaited(_status.close());
    unawaited(_changes.close());
    _subscription = null;
  }

  void _completeReady() {
    if (!_ready.isCompleted) {
      _ready.complete();
    }
  }

  Future<void> _readCurrent() async {
    final results = await _checkConnectivity();
    if (_streamReported) {
      return;
    }
    _emit(_isOnline(results));
  }

  void _onConnectivity(ConnectivityResults results) {
    _streamReported = true;
    _emit(_isOnline(results));
  }

  void _emit(bool isOnline) {
    if (_disposed) {
      return;
    }
    final changed = _status.hasValue && _status.value != isOnline;
    _status.addDistinct(isOnline);
    if (changed) {
      _changes.addSafe(isOnline);
    }
    _completeReady();
  }

  bool _isOnline(ConnectivityResults results) {
    return results.any((result) => result != .none);
  }
}
