import 'dart:async';
import 'dart:isolate';
import 'dart:math';

///
/// A class that performs data processing in a background isolate.
/// Inspired by the example from the Dart documentation. https://dart.dev/language/isolates
/// The difference that the handler is not static but passed among with the object/message.
///
class Worker {
  final SendPort _commands;
  final ReceivePort _responses;
  final _activeRequests = <int, Completer>{};
  bool _closed = false;
  int _maxActiveRequests = 0;

  // A little bit of statistics. Should be some time measurements added later.
  int get activeRequests => _activeRequests.length;
  int get maxActiveRequests => _maxActiveRequests;

  static Future<Worker> spawn({required String name}) async {
    // Create a receive port and add its initial message handler
    final connection = Completer<(ReceivePort, SendPort)>.sync();
    final initPort = RawReceivePort();
    initPort.handler = (initialMessage) {
      final commandPort = initialMessage as SendPort;
      connection.complete((ReceivePort.fromRawReceivePort(initPort), commandPort));
    };

    // Spawn the isolate
    try {
      final _ = await Isolate.spawn(_startRemoteIsolate, initPort.sendPort, debugName: name);
    } on Object {
      initPort.close();
      rethrow;
    }

    // Waiting for isolate's responding
    final (receivePort, sendPort) = await connection.future;
    return Worker._(receivePort, sendPort);
  }

  Future<R> process<M, R>(WorkerRequest<M, R> request) async {
    if (_closed) {
      throw StateError('Closed');
    }
    final completer = Completer.sync();
    _activeRequests[request.id] = completer;
    _maxActiveRequests = max(_maxActiveRequests, _activeRequests.length);
    _commands.send(request);
    return await completer.future;
  }

  Worker._(this._responses, this._commands) {
    // ...made static analysis happy with dynamics
    // ignore: avoid-dynamic
    final _ = _responses.listen((dynamic message) {
      // ...made static analysis happy with dynamics
      // ignore: avoid-dynamic, avoid-similar-names
      final (id, response) = message as (int, dynamic);
      final completer = _activeRequests.remove(id);
      if (completer == null) {
        throw StateError('No completer for id $id');
      }
      if (response is RemoteError) {
        completer.completeError(response, response.stackTrace);
      } else {
        completer.complete(response);
      }

      if (_closed && _activeRequests.isEmpty) _responses.close();
    });
  }

  static void _startRemoteIsolate(SendPort sendPort) {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    final _ = receivePort.listen((message) {
      if (message == 'shutdown') {
        receivePort.close();
        return;
      }
      _processMessage(sendPort, message as WorkerRequest);
    });
  }

  static void _processMessage(SendPort sendPort, WorkerRequest request) async {
    try {
      var result = await request.handler();
      if (result is Future) {
        result = await result;
      }
      sendPort.send((request.id, result));
    } catch (e) {
      sendPort.send((request.id, RemoteError(e.toString(), '')));
    }
  }

  void close() {
    if (_closed) {
      return;
    }

    _closed = true;
    _commands.send('shutdown');
    if (_activeRequests.isEmpty) _responses.close();
  }
}

abstract class WorkerRequest<M, R> {
  static var _idCounter = 0;

  final int id;
  final M data;

  Future<R> handler();

  WorkerRequest({required this.data}) : id = _idCounter += 1;
}
