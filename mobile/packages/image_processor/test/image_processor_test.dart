import 'dart:io';

import 'package:image_processor/image_processor.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('ImageProcessorException formats code and message', () {
    final error = ImageProcessorException(
      code: 2,
      message: 'failed to load image',
      inputPath: '/tmp/missing.png',
    );
    expect(
      error.toString(),
      'ImageProcessorException(2): failed to load image (/tmp/missing.png)',
    );
  });

  test('IsolateImageProcessor validates operation arguments', () async {
    final processor = IsolateImageProcessor();
    addTearDown(processor.dispose);

    await expectLater(
      processor.scaleImageFile(inputPath: 'any', maxWidth: 0, maxHeight: 10),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      processor.rotateImageFile(inputPath: 'any', degrees: 45),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('IsolateImageProcessor rejects requests after disposal', () async {
    final processor = IsolateImageProcessor();
    await processor.dispose();

    await expectLater(
      processor.rotateImageFile(inputPath: 'any', degrees: 180),
      throwsA(isA<StateError>()),
    );
  });

  test('scale and rotation share the build-hook worker queue', () async {
    final sample = File('example/assets/sample.png');
    expect(sample.existsSync(), isTrue, reason: 'run from package root');

    final outDir = await Directory.systemTemp.createTemp(
      'image_processor_test_',
    );
    addTearDown(() => outDir.delete(recursive: true));

    final processor = IsolateImageProcessor();
    addTearDown(processor.dispose);

    final scaledFuture = processor.scaleImageFile(
      inputPath: sample.path,
      maxWidth: 160,
      maxHeight: 120,
      outputDirectory: outDir.path,
    );
    final rotatedFuture = processor.rotateImageFile(
      inputPath: sample.path,
      degrees: 90,
      outputDirectory: outDir.path,
    );
    final outputs = await Future.wait([scaledFuture, rotatedFuture]);

    for (final outputPath in outputs) {
      expect(File(outputPath).existsSync(), isTrue);
      expect(p.extension(outputPath), '.jpg');
      expect(File(outputPath).lengthSync(), greaterThan(0));
    }
    expect(p.basename(outputs[0]), startsWith('scaled_'));
    expect(p.basename(outputs[1]), startsWith('rotated_'));
    expect(_jpegSize(File(outputs[0]).readAsBytesSync()), (160, 120));
    expect(_jpegSize(File(outputs[1]).readAsBytesSync()), (300, 400));
  });
}

(int, int) _jpegSize(List<int> bytes) {
  var offset = 2; // Skip SOI.
  while (offset + 8 < bytes.length) {
    if (bytes[offset] != 0xff) {
      offset++;
      continue;
    }
    final marker = bytes[offset + 1];
    final length = (bytes[offset + 2] << 8) | bytes[offset + 3];
    if (marker >= 0xc0 && marker <= 0xc3) {
      final height = (bytes[offset + 5] << 8) | bytes[offset + 6];
      final width = (bytes[offset + 7] << 8) | bytes[offset + 8];
      return (width, height);
    }
    offset += 2 + length;
  }
  throw FormatException('JPEG size marker not found');
}
