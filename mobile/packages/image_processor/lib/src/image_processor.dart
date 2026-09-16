/// Thrown when a native image processing operation fails.
class ImageProcessorException implements Exception {
  ImageProcessorException({
    required this.code,
    required this.message,
    this.inputPath,
  });

  /// Native [ImageProcessorError] code (non-zero).
  final int code;

  /// Short message from native `err_buf` (or a Dart fallback).
  final String message;

  /// Optional path that was being processed.
  final String? inputPath;

  @override
  String toString() {
    final path = inputPath == null ? '' : ' ($inputPath)';
    return 'ImageProcessorException($code): $message$path';
  }
}

/// Contract for native image file operations.
abstract class ImageProcessor {
  /// Scales [inputPath] to fit within [maxWidth] x [maxHeight] (downscale only)
  /// and writes a JPEG under [outputDirectory] (or the system temp directory).
  ///
  /// Returns the absolute path of the scaled file.
  Future<String> scaleImageFile({
    required String inputPath,
    required int maxWidth,
    required int maxHeight,
    String? outputDirectory,
  });

  /// Rotates [inputPath] clockwise by [degrees] and writes a JPEG under
  /// [outputDirectory] (or the system temp directory).
  ///
  /// [degrees] must be 0, 90, 180, or 270.
  Future<String> rotateImageFile({
    required String inputPath,
    required int degrees,
    String? outputDirectory,
  });

  /// Releases the worker (if any). Safe to call more than once.
  Future<void> dispose();
}
