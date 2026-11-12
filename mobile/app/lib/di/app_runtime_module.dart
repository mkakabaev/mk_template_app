import 'package:app_runtime/app_runtime.dart';
import 'package:injectable/injectable.dart';

@module
abstract class AppRuntimeModule() {
  @preResolve
  @lazySingleton
  Future<AppRuntime> appRuntime() async {
    final runtime = AppRuntime();
    await runtime.initialize();
    return runtime;
  }
}
