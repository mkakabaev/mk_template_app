import 'dart:io';

import 'package:flutter/services.dart';

/// Loads Roboto (+ Material Icons) from the Flutter SDK so goldens match CI
/// layout instead of the default Ahem test font (which is much wider).
Future<void> loadTestFonts() async {
  final fontsDir = _materialFontsDir();
  if (fontsDir == null) {
    throw StateError('Could not find Flutter material_fonts. Set FLUTTER_ROOT or run via FVM.');
  }

  Future<ByteData> font(String name) async {
    final bytes = await File('$fontsDir/$name').readAsBytes();
    return ByteData.view(bytes.buffer);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(font('Roboto-Thin.ttf'))
    ..addFont(font('Roboto-ThinItalic.ttf'))
    ..addFont(font('Roboto-Light.ttf'))
    ..addFont(font('Roboto-LightItalic.ttf'))
    ..addFont(font('Roboto-Regular.ttf'))
    ..addFont(font('Roboto-Italic.ttf'))
    ..addFont(font('Roboto-Medium.ttf'))
    ..addFont(font('Roboto-MediumItalic.ttf'))
    ..addFont(font('Roboto-Bold.ttf'))
    ..addFont(font('Roboto-BoldItalic.ttf'))
    ..addFont(font('Roboto-Black.ttf'))
    ..addFont(font('Roboto-BlackItalic.ttf'));
  await roboto.load();

  final icons = FontLoader('MaterialIcons')..addFont(font('MaterialIcons-Regular.otf'));
  await icons.load();
}

String? _materialFontsDir() {
  final roots = <String?>[Platform.environment['FLUTTER_ROOT'], _flutterRootFromWhich()];
  for (final root in roots) {
    if (root == null || root.isEmpty) {
      continue;
    }
    final dir = '$root/bin/cache/artifacts/material_fonts';
    if (Directory(dir).existsSync()) {
      return dir;
    }
  }
  return null;
}

String? _flutterRootFromWhich() {
  try {
    final flutterBin = Process.runSync('which', ['flutter']).stdout.toString().trim();
    if (flutterBin.isEmpty) {
      return null;
    }
    // .../bin/flutter → SDK root
    final binDir = File(flutterBin).parent.path;
    return Directory(binDir).parent.path;
  } catch (_) {
    return null;
  }
}
