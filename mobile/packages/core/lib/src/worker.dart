import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'logging.dart';

///
/// A class that performs data processing in a background isolate.
/// Inspired by the example from the Dart documentation. https://dart.dev/language/isolates
/// The difference that the handler is not static but passed among with the object/message.
///
class Worker {
  static Future<Worker> spawn({required String name}) async {
    final worker = Worker._(name);
    await worker._ensureStarted();
    return worker;
  }

  static void _startRemoteIsolate(SendPort sendPort) {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    receivePort.listen((Object? message) {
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
    } catch (e, st) {
      // Same isolate group: send the thrown object and its stack. Not every
      // exception is sendable (native resources, some closures) — RemoteError
      // keeps the stack as a string in that case.
      try {
        sendPort.send((request.id, e, st));
      } catch (_) {
        try {
          sendPort.send((request.id, RemoteError('$e', '$st'), StackTrace.fromString('$st')));
        } catch (sendError, sendStack) {
          Error.throwWithStackTrace(sendError, sendStack);
        }
      }
    }
  }

  final String _name;
  final _activeRequests = <int, Completer<dynamic>>{};
  bool _closed = false;
  bool _alive = false;
  int _maxActiveRequests = 0;
  int _generation = 0;
  SendPort? _commands;
  ReceivePort? _responses;
  Future<void>? _startFuture;
  _WorkerSpawn? _spawn;

  int get activeRequests => _activeRequests.length;
  int get maxActiveRequests => _maxActiveRequests;

  Worker._(this._name);

  void close() {
    if (_closed) {
      return;
    }

    _closed = true;
    final commands = _commands;
    if (commands == null) {
      _startFuture = null;
      return;
    }
    commands.send('shutdown');
    if (_activeRequests.isEmpty) {
      _responses?.close();
    }
  }

  Future<R> process<M, R>(WorkerRequest<M, R> request) async {
    if (_closed) {
      throw StateError('Closed');
    }
    await _ensureStarted();
    if (_closed) {
      throw StateError('Closed');
    }
    final commands = _commands;
    if (commands == null) {
      throw StateError('Worker is not running');
    }
    final completer = Completer<dynamic>();
    _activeRequests[request.id] = completer;
    _maxActiveRequests = max(_maxActiveRequests, _activeRequests.length);
    commands.send(request);
    return await completer.future as R;
  }

  Future<void> _ensureStarted() {
    if (_closed) {
      throw StateError('Closed');
    }
    if (_alive) {
      return Future<void>.value();
    }
    final existing = _startFuture;
    if (existing != null) {
      return existing;
    }
    final starting = _start();
    _startFuture = starting;
    return starting;
  }

  Future<void> _start() async {
    final generation = ++_generation;
    final connection = Completer<(ReceivePort, SendPort)>.sync();
    final initPort = RawReceivePort();
    final errorPort = ReceivePort();
    final exitPort = ReceivePort();
    final spawn = _WorkerSpawn(generation: generation, errorPort: errorPort, exitPort: exitPort);
    _spawn = spawn;

    initPort.handler = (Object? initialMessage) {
      final commandPort = initialMessage as SendPort;
      connection.complete((ReceivePort.fromRawReceivePort(initPort), commandPort));
    };

    errorPort.listen((Object? message) {
      final (error, stackTrace) = _decodeIsolateError(message);
      _failSpawn(spawn, connection, error, stackTrace);
    });
    
    exitPort.listen((Object? _) {
      _onSpawnExit(spawn, connection);
    });

    try {
      final isolate = await Isolate.spawn(
        _startRemoteIsolate,
        initPort.sendPort,
        debugName: _name,
        onError: errorPort.sendPort,
        onExit: exitPort.sendPort,
      );
      spawn.isolate = isolate;
      if (spawn.cleaned || _closed) {
        isolate.kill(priority: Isolate.immediate);
        initPort.close();
        throw StateError(_closed ? 'Closed' : '$_name isolate exited');
      }
      final (receivePort, sendPort) = await connection.future;
      if (spawn.cleaned || _closed) {
        isolate.kill(priority: Isolate.immediate);
        receivePort.close();
        throw StateError(_closed ? 'Closed' : '$_name isolate exited');
      }
      spawn.responses = receivePort;
      _responses = receivePort;
      _commands = sendPort;
      _alive = true;
      _listenResponses(receivePort);
    } catch (error, stackTrace) {
      initPort.close();
      if (!spawn.cleaned) {
        _cleanupSpawn(spawn, kill: true);
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  void _listenResponses(ReceivePort receivePort) {
    receivePort.listen((Object? message) {
      switch (message) {
        case (int id, Object error, StackTrace stackTrace):
          final completer = _activeRequests.remove(id);
          if (completer != null && !completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        case (int id, Object? value):
          final completer = _activeRequests.remove(id);
          if (completer != null && !completer.isCompleted) {
            completer.complete(value);
          }
        default:
          final error = StateError('Unexpected worker message: $message');
          AppLog.error(error, StackTrace.current, message: '$_name isolate');
          return;
      }
      if (_closed && _activeRequests.isEmpty) {
        _responses?.close();
      }
    });
  }

  void _failSpawn(
    _WorkerSpawn spawn,
    Completer<(ReceivePort, SendPort)> connection,
    Object error,
    StackTrace stackTrace,
  ) {
    if (spawn.failed || spawn.generation != _generation) {
      return;
    }
    spawn.failed = true;
    AppLog.error(error, stackTrace, message: '$_name isolate');
    // Drop the isolate before completing waiters. Completers can resume callers
    // immediately, and those callers must observe a worker that can be restarted.
    _cleanupSpawn(spawn, kill: true);
    if (!connection.isCompleted) {
      connection.completeError(error, stackTrace);
    }
    _failActive(error, stackTrace);
  }

  void _onSpawnExit(_WorkerSpawn spawn, Completer<(ReceivePort, SendPort)> connection) {
    if (spawn.cleaned || spawn.generation != _generation) {
      return;
    }
    if (_closed || spawn.failed) {
      _cleanupSpawn(spawn, kill: false);
      return;
    }
    final error = StateError('$_name isolate exited');
    final stackTrace = StackTrace.current;
    AppLog.error(error, stackTrace, message: '$_name isolate exited');
    _cleanupSpawn(spawn, kill: false);
    if (!connection.isCompleted) {
      connection.completeError(error, stackTrace);
    }
    _failActive(error, stackTrace);
  }

  void _cleanupSpawn(_WorkerSpawn spawn, {required bool kill}) {
    if (spawn.cleaned) {
      return;
    }
    spawn.cleaned = true;
    if (spawn.generation == _generation) {
      _generation++;
      _alive = false;
      _commands = null;
      _startFuture = null;
      if (identical(_responses, spawn.responses)) {
        _responses = null;
      }
      if (identical(_spawn, spawn)) {
        _spawn = null;
      }
    }
    _closeQuietly(spawn.responses);
    _closeQuietly(spawn.errorPort);
    _closeQuietly(spawn.exitPort);
    if (kill) {
      spawn.isolate?.kill(priority: Isolate.immediate);
    }
  }

  void _failActive(Object error, StackTrace stackTrace) {
    final pending = Map<int, Completer<dynamic>>.of(_activeRequests);
    _activeRequests.clear();
    for (final completer in pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    }
  }
}

final class _WorkerSpawn {
  _WorkerSpawn({required this.generation, required this.errorPort, required this.exitPort});

  final int generation;
  final ReceivePort errorPort;
  final ReceivePort exitPort;
  ReceivePort? responses;
  Isolate? isolate;
  bool failed = false;
  bool cleaned = false;
}

void _closeQuietly(ReceivePort? port) {
  if (port == null) {
    return;
  }
  try {
    port.close();
  } on StateError {
    // Shutdown or an earlier failure already closed this port.
  }
}

(Object, StackTrace) _decodeIsolateError(Object? message) {
  if (message is List && message.length >= 2) {
    final errorText = '${message[0]}';
    final stackText = '${message[1]}';
    return (RemoteError(errorText, stackText), StackTrace.fromString(stackText));
  }
  return (StateError('Isolate error: $message'), StackTrace.current);
}

abstract class WorkerRequest<M, R> {
  static var _idCounter = 0;

  final int id;
  final M data;

  Future<R> handler();

  WorkerRequest({required this.data}) : id = _idCounter += 1;
}
