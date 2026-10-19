import 'dart:async';

import 'package:app/di/di.dart';
import 'package:app/services/reachability/reachability_service.dart';
import 'package:core/core.dart';

import '../../domain/entities/reachability.dart';
import '../../domain/repositories/reachability_repository.dart';

@LazySingleton(as: ReachabilityRepository)
class ReachabilityRepositoryImpl implements ReachabilityRepository {
  final BehaviorSubject<Reachability> _status;
  final _ready = Completer<void>();
  late final StreamSubscription<bool> _subscription;

  @override
  Future<void> get ready => _ready.future;

  ReachabilityRepositoryImpl(ReachabilityService service) : _status = BehaviorSubject.seeded(_initial(service)) {
    if (service.status.hasValue) {
      _completeReady();
    }
    _subscription = service.status.listen((isOnline) {
      _status.addDistinct(_map(isOnline));
      _completeReady();
    });
  }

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

  static Reachability _initial(ReachabilityService service) {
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
