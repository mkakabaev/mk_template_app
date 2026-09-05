import 'package:app/router.dart';
// import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

// import 'flavors.dart';
// import 'pages/my_home_page.dart';

// class App extends StatelessWidget {
//   const App({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: F.title,
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: _flavorBanner(child: MyHomePage(), show: kDebugMode),
//     );
//   }

//   Widget _flavorBanner({required Widget child, bool show = true}) => show
//       ? Banner(
//           location: BannerLocation.topStart,
//           message: F.name,
//           color: Colors.green.withAlpha(150),
//           textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.0, letterSpacing: 1.0),
//           textDirection: .ltr,
//           child: child,
//         )
//       : Container(child: child);
// }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CABloc Demo',
      routerConfig: router,
      darkTheme: ThemeData.dark(),
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple)),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        multitouchDragStrategy:
            MultitouchDragStrategy.latestPointer, // Disable double+ scroll speed. Since Flutter 3.19.0
      ),
    );
  }
}
