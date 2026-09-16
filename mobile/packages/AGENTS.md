# Packages

`core/` is the Dart kernel (`Result`, `MyError`, `ValueState`, `Worker`). No Flutter.

`image_processor/` is a pure-FFI learning package (`package_ffi` + build hooks, stb operations + a shared isolate job queue). See its README.

App architecture lives under `mobile/app/`: [Clean architecture](/mobile/app/docs/clean-architecture.md).
