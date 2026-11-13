import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import 'support/scripted_cache_manager.dart';

void main() {
  late ScriptedCacheManager images;

  setUp(() async {
    imageCache.clear();
    imageCache.clearLiveImages();
    images = _cache = ScriptedCacheManager();
  });

  tearDown(() async {
    await images.dispose();
  });

  testWidgets('shows an offline icon while offline and loads when internet returns', (tester) async {
    images.script.add(const SocketException('down'));
    images.script.add(_pngBytes());

    await tester.pumpWidget(_app(_image('https://img.test/offline.png', isOffline: true), size: 40));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(images.calls, 1);

    await tester.pumpWidget(_app(_image('https://img.test/offline.png', isOffline: false), size: 40));
    await tester.pump();
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(images.calls, 2);
  });

  testWidgets('keeps a loaded image when the connection drops', (tester) async {
    images.script.add(_pngBytes());

    await tester.pumpWidget(_app(_image('https://img.test/kept.png', isOffline: false), size: 40));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(find.byType(AppProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);

    await tester.pumpWidget(_app(_image('https://img.test/kept.png', isOffline: true), size: 40));
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
    expect(find.byType(AppProgressIndicator), findsNothing);
    expect(images.calls, 1);
  });

  testWidgets('shows a spinner while the cached image is downloading', (tester) async {
    images.holdOpen = true;

    await tester.pumpWidget(_app(_image('https://img.test/loading.png', isOffline: false), size: 40));
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppProgressIndicator), findsOneWidget);
    expect(images.calls, 1);
  });

  testWidgets('shows a not-found icon when the image is missing', (tester) async {
    images.script.add(AppError('missing', type: .notFound));

    await tester.pumpWidget(_app(_image('https://img.test/missing.png', isOffline: false), size: 240));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(find.text('Image not found'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(tester.getSemantics(find.byIcon(Icons.broken_image_outlined)).label, 'Image not found');
    expect(images.calls, 1);
  });

  testWidgets('shows a failure tooltip until the device is offline, then loads when internet returns', (tester) async {
    images.script.add(const SocketException('down'));

    await tester.pumpWidget(_app(_image('https://img.test/dropped.png', isOffline: false), size: 40));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    // flutter_test's find.byTooltip only matches package:flutter/material Tooltip.
    expect(_findMaterialUiTooltip("Couldn't load image"), findsOneWidget);

    await tester.pumpWidget(_app(_image('https://img.test/dropped.png', isOffline: true), size: 40));
    await tester.pump();
    await tester.pump();

    expect(_findMaterialUiTooltip("Couldn't load image"), findsNothing);
    expect(tester.getSemantics(find.byIcon(Icons.broken_image_outlined)).label, 'No internet connection');

    images.script.add(_pngBytes());
    await tester.pumpWidget(_app(_image('https://img.test/dropped.png', isOffline: false), size: 40));
    await tester.pump();
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(images.calls, 2);
  });

  testWidgets('uses the progress builder while downloading', (tester) async {
    images.holdOpen = true;

    await tester.pumpWidget(
      _app(
        _image(
          'https://img.test/custom.png',
          isOffline: false,
          progressBuilder: (context) => const Text('Loading image'),
        ),
        size: 40,
      ),
    );
    await tester.pump();

    expect(find.text('Loading image'), findsOneWidget);
    expect(find.byType(AppProgressIndicator), findsNothing);
  });

  testWidgets('uses the error builder', (tester) async {
    images.script.add(AppError('missing', type: .notFound));

    await tester.pumpWidget(
      _app(
        _image(
          'https://img.test/custom-error.png',
          isOffline: true,
          errorBuilder: (context, error, isOffline) => Text('${error.type.name}:$isOffline'),
        ),
        size: 40,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('notFound:true'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
  });

  testWidgets('paints the background and falls back when the error builder returns null', (tester) async {
    images.script.add(const SocketException('down'));

    await tester.pumpWidget(
      _app(
        _image(
          'https://img.test/fallback.png',
          isOffline: false,
          backgroundColor: const Color(0xFF112233),
          errorBuilder: (context, error, isOffline) => null,
        ),
        size: 40,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(
      find.byWidgetPredicate((widget) => widget is ColoredBox && widget.color == const Color(0xFF112233)),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });
}

late ScriptedCacheManager _cache;

Widget _image(
  String url, {
  required bool isOffline,
  Color? backgroundColor,
  ImageProgressBuilder? progressBuilder,
  ImageErrorBuilder? errorBuilder,
}) {
  return AppImage(
    url: url,
    isOffline: isOffline,
    cacheManager: _cache,
    backgroundColor: backgroundColor,
    progressBuilder: progressBuilder,
    errorBuilder: errorBuilder,
  );
}

Widget _app(Widget child, {required double size}) {
  return MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: size, height: size, child: child),
      ),
    ),
  );
}

Finder _findMaterialUiTooltip(String message) {
  return find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message == message,
    description: 'material_ui Tooltip("$message")',
  );
}

Uint8List _pngBytes() => Uint8List.fromList(_png);

const _png = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];
