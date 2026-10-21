import 'package:get_it/get_it.dart';

export 'package:injectable/injectable.dart'
    show injectable, LazySingleton, lazySingleton, Singleton, module, ignoreParam;

/// Same process-wide locator as the app composition root.
final getIt = GetIt.instance;
