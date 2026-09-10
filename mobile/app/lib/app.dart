import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:app/navigation/router.dart';

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MK Template App',
      routerConfig: _router,
      darkTheme: ThemeData.dark(),
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple)),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        // Disable double+ scroll speed. Since Flutter 3.19.0
        multitouchDragStrategy: .latestPointer,
      ),
    );
  }
}
