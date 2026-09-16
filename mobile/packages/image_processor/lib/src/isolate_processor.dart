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

  final Map<int, Completer<String>> _pending = <int, Completer<String>>{};
  int _nextId = 0;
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
    final workerFuture = _worker;
    _worker = null;
    if (workerFuture == null) {
      return;
    }
    final handle = await workerFuture;
    handle.sendPort.send(const _ShutdownRequest());
    handle.isolate.kill(priority: Isolate.immediate);
    handle.receivePort.close();
    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IsolateImageProcessor disposed'));
      }
    }
    _pending.clear();
  }

  Future<_WorkerHandle> _startWorker() async {
    final ready = Completer<SendPort>();
    final receivePort = ReceivePort()
      ..listen((Object? message) {
        if (message is SendPort) {
          ready.complete(message);
          return;
        }
        if (message is _ProcessingResponse) {
          final completer = _pending.remove(message.id);
          if (completer == null) {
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
        throw UnsupportedError('Unsupported message: ${message.runtimeType}');
      });

    final isolate = await Isolate.spawn(
      _workerMain,
      receivePort.sendPort,
      debugName: 'image_processor_worker',
    );

    final sendPort = await ready.future;
    return _WorkerHandle(
      isolate: isolate,
      sendPort: sendPort,
      receivePort: receivePort,
    );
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
  });

  final Isolate isolate;
  final SendPort sendPort;
  final ReceivePort receivePort;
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

void _workerMain(SendPort mainSendPort) {
  final workerReceivePort = ReceivePort()
    ..listen((Object? message) {
      if (message is _ShutdownRequest) {
        return;
      }
      switch (message) {
        case _ScaleRequest():
          mainSendPort.send(_scaleSync(message));
        case _RotateRequest():
          mainSendPort.send(_rotateSync(message));
        default:
          throw UnsupportedError('Unsupported message: ${message.runtimeType}');
      }
    });
  mainSendPort.send(workerReceivePort.sendPort);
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
