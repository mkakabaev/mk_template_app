import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/reachability/data/repositories/reachability_repository+impl.dart';
import 'package:app/features/reachability/domain/entities/reachability.dart';
import 'package:app/services/reachability/reachability_service.dart';
import 'package:core/core.dart';

void main() {
  test('maps the current service status and later changes', () async {
    final reachability = _Service(false);
    addTearDown(reachability.dispose);
    final repository = ReachabilityRepositoryImpl(reachability);
    addTearDown(repository.dispose);

    await repository.ready;
    expect(repository.observe().value, Reachability.offline);

    reachability.emit(true);
    await Future<void>.delayed(Duration.zero);

    expect(repository.observe().value, Reachability.online);
  });

  test('stays online until the service reports a status', () async {
    final reachability = _Service(null);
    addTearDown(reachability.dispose);
    final repository = ReachabilityRepositoryImpl(reachability);
    addTearDown(repository.dispose);

    expect(repository.observe().value, Reachability.online);

    var ready = false;
    unawaited(() async {
      await repository.ready;
      ready = true;
    }());
    await Future<void>.delayed(Duration.zero);
    expect(ready, isFalse);

    reachability.emit(false);
    await repository.ready;

    expect(repository.observe().value, Reachability.offline);
  });
}

class _Service implements ReachabilityService {
  final BehaviorSubject<bool> _status;
  final _changes = StreamController<bool>.broadcast();

  @override
  ValueStream<bool> get status => _status;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<void> get ready => Future<void>.value();

  _Service(bool? initial) : _status = BehaviorSubject<bool>(sync: true) {
    if (initial != null) {
      _status.add(initial);
    }
  }

  Future<void> dispose() async {
    await _status.close();
    await _changes.close();
  }

  void emit(bool isOnline) {
    _status.add(isOnline);
    _changes.add(isOnline);
  }
}
