import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import 'bindings/image_processor_bindings_generated.dart' as bindings;
import 'image_processor.dart';

/// Runs all native image operations on one long-lived worker isolate.
///
/// Scale and rotation jobs share one queue and are processed serially.
class IsolateImageProcessor implements ImageProcessor {
  IsolateImageProcessor();

  static final shared = IsolateImageProcessor();

  /// Called on the spawning isolate for Dart failures and worker death.
  ///
  /// Native [ImageProcessorException] results stay on the job [Future]. The app
  /// attaches this to its logger; the package does not depend on that logger.
  static void Function(Object error, StackTrace stackTrace)? onUnexpectedError;

  final Map<int, Completer<String>> _pending = <int, Completer<String>>{};
  int _nextId = 0;
  int _workerGeneration = 0;
  Future<_WorkerHandle>? _worker;
  bool _disposed = false;

  @override
  Future<String> scaleImageFile({
    required String inputPath,
    required int maxWidth,
    required int maxHeight,
    String? outputDirectory,
  }) async {
    _ensureActive();
    if (maxWidth <= 0 || maxHeight <= 0) {
      throw ArgumentError('maxWidth and maxHeight must be positive');
    }

    final paths = await _preparePaths(
      inputPath: inputPath,
      outputDirectory: outputDirectory,
      outputPrefix: 'scaled',
    );
    return _enqueue(
      (id) => _ScaleRequest(
        id: id,
        inputPath: paths.inputPath,
        outputPath: paths.outputPath,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      ),
    );
  }

  @override
  Future<String> rotateImageFile({
    required String inputPath,
    required int degrees,
    String? outputDirectory,
  }) async {
    _ensureActive();
    if (degrees != 0 && degrees != 90 && degrees != 180 && degrees != 270) {
      throw ArgumentError.value(
        degrees,
        'degrees',
        'must be one of 0, 90, 180, or 270',
      );
    }

    final paths = await _preparePaths(
      inputPath: inputPath,
      outputDirectory: outputDirectory,
      outputPrefix: 'rotated',
    );
    return _enqueue(
      (id) => _RotateRequest(
        id: id,
        inputPath: paths.inputPath,
        outputPath: paths.outputPath,
        degrees: degrees,
      ),
    );
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _workerGeneration++;
    final workerFuture = _worker;
    _worker = null;
    if (workerFuture != null) {
      try {
        final handle = await workerFuture;
        handle.sendPort.send(const _ShutdownRequest());
        handle.isolate.kill(priority: Isolate.immediate);
        _closeQuietly(handle.receivePort);
        _closeQuietly(handle.errorPort);
        _closeQuietly(handle.exitPort);
      } catch (_) {
        // Startup failed or the worker already exited. Pending jobs are failed below.
      }
    }
    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IsolateImageProcessor disposed'));
      }
    }
    _pending.clear();
  }

  Future<_WorkerHandle> _startWorker() {
    final generation = ++_workerGeneration;
    final future = _startWorkerBody(generation);
    unawaited(
      future.then<void>(
        (_) {},
        onError: (Object _, StackTrace _) {
          if (identical(_worker, future)) {
            _worker = null;
          }
        },
      ),
    );
    return future;
  }

  Future<_WorkerHandle> _startWorkerBody(int generation) async {
    final ready = Completer<SendPort>();
    final receivePort = ReceivePort();
    final errorPort = ReceivePort();
    final exitPort = ReceivePort();
    var reported = false;
    var portsClosed = false;

    void closePorts() {
      if (portsClosed) {
        return;
      }
      portsClosed = true;
      _closeQuietly(receivePort);
      _closeQuietly(errorPort);
      _closeQuietly(exitPort);
    }

    receivePort.listen((Object? message) {
      if (message is SendPort) {
        if (!ready.isCompleted) {
          ready.complete(message);
        }
        return;
      }
      if (message is _ProcessingResponse) {
        final completer = _pending.remove(message.id);
        if (completer == null || completer.isCompleted) {
          return;
        }
        if (message.errorCode == 0) {
          completer.complete(message.outputPath);
        } else {
          completer.completeError(
            ImageProcessorException(
              code: message.errorCode,
              message: message.errorMessage,
              inputPath: message.inputPath,
            ),
          );
        }
        return;
      }
      if (message is _JobFailure) {
        final completer = _pending.remove(message.id);
        IsolateImageProcessor.onUnexpectedError?.call(
          message.error,
          message.stackTrace,
        );
        if (completer != null && !completer.isCompleted) {
          completer.completeError(message.error, message.stackTrace);
        }
        return;
      }
      throw UnsupportedError('Unsupported message: ${message.runtimeType}');
    });

    errorPort.listen((Object? message) {
      if (reported || _disposed || generation != _workerGeneration) {
        return;
      }
      reported = true;
      final (error, stackTrace) = _decodeIsolateError(message);
      if (!ready.isCompleted) {
        ready.completeError(error, stackTrace);
      }
      _abandonWorker(generation, error, stackTrace);
      closePorts();
    });
    exitPort.listen((Object? _) {
      if (reported || _disposed || generation != _workerGeneration) {
        return;
      }
      reported = true;
      final error = StateError('image_processor isolate exited');
      final stackTrace = StackTrace.current;
      if (!ready.isCompleted) {
        ready.completeError(error, stackTrace);
      }
      _abandonWorker(generation, error, stackTrace);
      closePorts();
    });

    final isolate = await Isolate.spawn(
      _workerMain,
      receivePort.sendPort,
      debugName: 'image_processor_worker',
      onError: errorPort.sendPort,
      onExit: exitPort.sendPort,
    );

    try {
      final sendPort = await ready.future;
      if (_disposed || generation != _workerGeneration) {
        isolate.kill(priority: Isolate.immediate);
        throw StateError('IsolateImageProcessor has been disposed');
      }
      return _WorkerHandle(
        isolate: isolate,
        sendPort: sendPort,
        receivePort: receivePort,
        errorPort: errorPort,
        exitPort: exitPort,
      );
    } catch (error) {
      isolate.kill(priority: Isolate.immediate);
      closePorts();
      rethrow;
    }
  }

  void _abandonWorker(int generation, Object error, StackTrace stackTrace) {
    if (_disposed || generation != _workerGeneration) {
      return;
    }
    _workerGeneration++;
    _worker = null;
    IsolateImageProcessor.onUnexpectedError?.call(error, stackTrace);
    final pending = List<Completer<String>>.of(_pending.values);
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    }
  }

  void _ensureActive() {
    if (_disposed) {
      throw StateError('IsolateImageProcessor has been disposed');
    }
  }

  Future<_ProcessingPaths> _preparePaths({
    required String inputPath,
    required String outputPrefix,
    String? outputDirectory,
  }) async {
    final input = File(inputPath);
    if (!input.existsSync()) {
      throw ArgumentError.value(inputPath, 'inputPath', 'file does not exist');
    }
    final outDir = outputDirectory ?? Directory.systemTemp.path;
    await Directory(outDir).create(recursive: true);
    return _ProcessingPaths(
      inputPath: input.absolute.path,
      outputPath: p.join(outDir, '${outputPrefix}_${_uniqueSuffix()}.jpg'),
    );
  }

  Future<String> _enqueue(
    _ProcessingRequest Function(int id) createRequest,
  ) async {
    // Public methods perform the same check before preparing paths, but that
    // preparation awaits filesystem work. Check again at the queue boundary
    // so a concurrent dispose cannot enqueue a new job.
    _ensureActive();
    final handle = await (_worker ??= _startWorker());
    // dispose() may have run while a newly spawned worker was becoming ready.
    _ensureActive();
    final id = _nextId++;
    final completer = Completer<String>();
    _pending[id] = completer;
    handle.sendPort.send(createRequest(id));
    return completer.future;
  }
}

class _ProcessingPaths {
  const _ProcessingPaths({required this.inputPath, required this.outputPath});

  final String inputPath;
  final String outputPath;
}

class _WorkerHandle {
  _WorkerHandle({
    required this.isolate,
    required this.sendPort,
    required this.receivePort,
    required this.errorPort,
    required this.exitPort,
  });

  final Isolate isolate;
  final SendPort sendPort;
  final ReceivePort receivePort;
  final ReceivePort errorPort;
  final ReceivePort exitPort;
}

abstract class _ProcessingRequest {
  const _ProcessingRequest({
    required this.id,
    required this.inputPath,
    required this.outputPath,
  });

  final int id;
  final String inputPath;
  final String outputPath;
}

class _ScaleRequest extends _ProcessingRequest {
  const _ScaleRequest({
    required super.id,
    required super.inputPath,
    required super.outputPath,
    required this.maxWidth,
    required this.maxHeight,
  });

  final int maxWidth;
  final int maxHeight;
}

class _RotateRequest extends _ProcessingRequest {
  const _RotateRequest({
    required super.id,
    required super.inputPath,
    required super.outputPath,
    required this.degrees,
  });

  final int degrees;
}

class _ProcessingResponse {
  const _ProcessingResponse({
    required this.id,
    required this.inputPath,
    required this.outputPath,
    required this.errorCode,
    required this.errorMessage,
  });

  final int id;
  final String inputPath;
  final String outputPath;
  final int errorCode;
  final String errorMessage;
}

class _ShutdownRequest {
  const _ShutdownRequest();
}

class _JobFailure {
  const _JobFailure({
    required this.id,
    required this.error,
    required this.stackTrace,
  });

  final int id;
  final Object error;
  final StackTrace stackTrace;
}

void _workerMain(SendPort mainSendPort) {
  final workerReceivePort = ReceivePort()
    ..listen((Object? message) {
      try {
        switch (message) {
          case _ShutdownRequest():
            return;
          case _ScaleRequest():
            mainSendPort.send(_scaleSync(message));
          case _RotateRequest():
            mainSendPort.send(_rotateSync(message));
          default:
            throw UnsupportedError(
              'Unsupported message: ${message.runtimeType}',
            );
        }
      } catch (error, stackTrace) {
        if (message is _ProcessingRequest) {
          _sendJobFailure(mainSendPort, message.id, error, stackTrace);
          return;
        }
        Error.throwWithStackTrace(error, stackTrace);
      }
    });
  mainSendPort.send(workerReceivePort.sendPort);
}

void _sendJobFailure(
  SendPort port,
  int id,
  Object error,
  StackTrace stackTrace,
) {
  try {
    port.send(_JobFailure(id: id, error: error, stackTrace: stackTrace));
  } catch (_) {
    port.send(
      _JobFailure(
        id: id,
        error: RemoteError('$error', '$stackTrace'),
        stackTrace: StackTrace.fromString('$stackTrace'),
      ),
    );
  }
}

void _closeQuietly(ReceivePort port) {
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
    return (
      RemoteError(errorText, stackText),
      StackTrace.fromString(stackText),
    );
  }
  return (StateError('Isolate error: $message'), StackTrace.current);
}

_ProcessingResponse _scaleSync(_ScaleRequest request) {
  final inPtr = request.inputPath.toNativeUtf8();
  final outPtr = request.outputPath.toNativeUtf8();
  final errPtr = calloc<Char>(256);
  try {
    // `@Native` symbol from the build-hook code asset — no DynamicLibrary.open.
    final code = bindings.scale_image(
      inPtr.cast(),
      request.maxWidth,
      request.maxHeight,
      outPtr.cast(),
      errPtr,
      256,
    );
    final errMessage = errPtr.cast<Utf8>().toDartString();
    return _ProcessingResponse(
      id: request.id,
      inputPath: request.inputPath,
      outputPath: request.outputPath,
      errorCode: code,
      errorMessage: errMessage.isEmpty ? 'native error $code' : errMessage,
    );
  } finally {
    malloc.free(inPtr);
    malloc.free(outPtr);
    calloc.free(errPtr);
  }
}

_ProcessingResponse _rotateSync(_RotateRequest request) {
  final inPtr = request.inputPath.toNativeUtf8();
  final outPtr = request.outputPath.toNativeUtf8();
  final errPtr = calloc<Char>(256);
  try {
    final code = bindings.rotate_image(
      inPtr.cast(),
      request.degrees,
      outPtr.cast(),
      errPtr,
      256,
    );
    final errMessage = errPtr.cast<Utf8>().toDartString();
    return _ProcessingResponse(
      id: request.id,
      inputPath: request.inputPath,
      outputPath: request.outputPath,
      errorCode: code,
      errorMessage: errMessage.isEmpty ? 'native error $code' : errMessage,
    );
  } finally {
    malloc.free(inPtr);
    malloc.free(outPtr);
    calloc.free(errPtr);
  }
}

String _uniqueSuffix() {
  final now = DateTime.now().microsecondsSinceEpoch;
  final rand = Random().nextInt(1 << 32);
  return '${now}_$rand';
}
