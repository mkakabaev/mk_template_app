import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/reachability.dart';
import '../../domain/repositories/reachability_repository.dart';
import '../data_sources/reachability_data_source.dart';

@LazySingleton(as: ReachabilityRepository)
class ReachabilityRepositoryImpl implements ReachabilityRepository {
  final BehaviorSubject<Reachability> _status;
  final _ready = Completer<void>();
  late final StreamSubscription<bool> _subscription;

  @override
  Future<void> get ready => _ready.future;

  ReachabilityRepositoryImpl(ReachabilityDataSource service) : _status = BehaviorSubject.seeded(_initial(service)) {
    if (service.status.hasValue) {
      _completeReady();
    }
    _subscription = service.status.listen((isOnline) {
      _status.addDistinct(_map(isOnline));
      _completeReady();
    });
  }

  @visibleForTesting
  Future<void> dispose() async {
    await _subscription.cancel();
    await _status.close();
  }

  @override
  ValueStream<Reachability> observe() => _status.stream;

  void _completeReady() {
    if (!_ready.isCompleted) {
      _ready.complete();
    }
  }

  static Reachability _initial(ReachabilityDataSource service) {
    if (!service.status.hasValue) {
      return .online;
    }
    return _map(service.status.value);
  }

  static Reachability _map(bool isOnline) {
    if (isOnline) {
      return .online;
    }
    return .offline;
  }
}
