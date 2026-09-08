import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:app/navigation/router.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CABloc Demo',
      routerConfig: createAppRouter(),
      darkTheme: ThemeData.dark(),
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple)),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        // Disable double+ scroll speed. Since Flutter 3.19.0
        multitouchDragStrategy: MultitouchDragStrategy.latestPointer,
      ),
    );
  }
}
