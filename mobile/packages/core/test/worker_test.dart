import 'dart:async';
import 'dart:isolate';

import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  late List<LogOutput> previousOutputs;

  setUp(() {
    previousOutputs = LoggerObject.outputs;
  });

  tearDown(() {
    LoggerObject.outputs = previousOutputs;
  });

  test('handler errors stay on the future and are not logged as isolate failures', () async {
    final output = _RecordingOutput();
    LoggerObject.outputs = [output];

    final worker = await Worker.spawn(name: 'handler-errors');
    addTearDown(worker.close);

    await expectLater(worker.process(_ThrowRequest()), throwsA(isA<StateError>()));
    expect(output.messages, isEmpty);
    expect(await worker.process(_ValueRequest(7)), 7);
  });

  test('uncaught isolate errors fail in-flight work, are logged, and the worker restarts', () async {
    final output = _RecordingOutput();
    LoggerObject.outputs = [output];

    final worker = await Worker.spawn(name: 'uncaught');
    addTearDown(worker.close);

    await expectLater(worker.process(_HangAndBoom()).timeout(const Duration(seconds: 5)), throwsA(isA<RemoteError>()));
    expect(output.messages, isNotEmpty);
    expect(output.messages.single.$1, contains('uncaught isolate'));
    expect(output.messages.single.$2, isA<RemoteError>());
    expect(output.messages.single.$3, isNotNull);

    expect(await worker.process(_ValueRequest(3)), 3);
  });
}

final class _RecordingOutput implements LogOutput {
  final messages = <(String, Object?, StackTrace?)>[];

  @override
  void write(String message, {Object? error, StackTrace? stackTrace}) {
    messages.add((message, error, stackTrace));
  }
}

final class _ValueRequest extends WorkerRequest<int, int> {
  _ValueRequest(int value) : super(data: value);

  @override
  Future<int> handler() async {
    return data;
  }
}

final class _ThrowRequest extends WorkerRequest<int, int> {
  _ThrowRequest() : super(data: 0);

  @override
  Future<int> handler() async {
    throw StateError('nope');
  }
}

final class _HangAndBoom extends WorkerRequest<int, int> {
  _HangAndBoom() : super(data: 0);

  @override
  Future<int> handler() async {
    Future<void>.error(StateError('boom'));
    return Completer<int>().future;
  }
}
