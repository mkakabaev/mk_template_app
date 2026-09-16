import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_processor/image_processor.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final ImageProcessor _processor = IsolateImageProcessor();

  String? _inputPath;
  String? _scaledPath;
  String? _rotatedPath;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _processSample();
  }

  @override
  void dispose() {
    _processor.dispose();
    super.dispose();
  }

  Future<void> _processSample() async {
    setState(() {
      _busy = true;
      _error = null;
      _scaledPath = null;
      _rotatedPath = null;
    });

    try {
      final docs = await getApplicationDocumentsDirectory();
      final inputPath = p.join(docs.path, 'sample.png');
      final bytes = await rootBundle.load('assets/sample.png');
      await File(
        inputPath,
      ).writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      // Both operations are submitted to the same worker-isolate queue.
      final scaledFuture = _processor.scaleImageFile(
        inputPath: inputPath,
        maxWidth: 160,
        maxHeight: 120,
      );
      final rotatedFuture = _processor.rotateImageFile(
        inputPath: inputPath,
        degrees: 90,
      );
      final outputs = await Future.wait([scaledFuture, rotatedFuture]);

      if (!mounted) {
        return;
      }
      setState(() {
        _inputPath = inputPath;
        _scaledPath = outputs[0];
        _rotatedPath = outputs[1];
        _busy = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.toString();
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('image_processor')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Pure dart:ffi → shared C lib (stb). '
                'Work runs on one long-lived worker isolate.',
              ),
              const SizedBox(height: 16),
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                Text(
                  'Error: $_error',
                  style: const TextStyle(color: Colors.red),
                ),
              if (_inputPath != null) Text('Input: $_inputPath'),
              if (_scaledPath != null && _rotatedPath != null) ...[
                Text('Scaled: $_scaledPath'),
                Text('Rotated: $_rotatedPath'),
                const SizedBox(height: 12),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Image.file(
                          File(_inputPath!),
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Image.file(
                          File(_scaledPath!),
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Image.file(
                          File(_rotatedPath!),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _processSample,
                child: const Text('Process again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
