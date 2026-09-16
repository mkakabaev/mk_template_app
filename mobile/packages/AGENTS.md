# Packages

`core/` is the Dart kernel (`Result`, `MyError`, `ValueState`, `Worker`). No Flutter.

`image_processor/` is a pure-FFI learning package (`package_ffi` + build hooks, stb operations + a shared isolate job queue). See its README.

`platform_monitor/` is a learning Flutter plugin demonstrating Pigeon `HostApi`, `FlutterApi`, and `EventChannelApi`.

Regenerate Pigeon and ffigen bindings from their configurations; do not edit generated files manually.

App architecture lives under `mobile/app/`: [Clean architecture](/mobile/app/docs/clean-architecture.md).
