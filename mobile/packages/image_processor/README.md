# image_processor

Learning package: **pure FFI** image processing for Android and iOS. It
currently supports aspect-preserving scaling and clockwise rotation.

Dart calls a small C ABI built around [nothings/stb](https://github.com/nothings/stb). There are **no MethodChannels**.

## Modern packaging: `package_ffi` + build hooks (this package)

As of Flutter 3.38+, the recommended template for this is `package_ffi`.

The build hook is `hook/build.dart`. Dart runs that file by convention when the package depends on `package:hooks`; `pubspec.yaml` does not name the script. The hook uses `package:native_toolchain_c` to compile `src/image_processor.c`, with `third_party/stb` on the include path, into a code asset. Dart binds with `@Native` (via `ffigen` `ffi-native:`). Flutter/Dart resolve the library at runtime — **no** per-OS packaging for the C lib:

| Concern | This package (`package_ffi`) | Legacy `plugin_ffi` |
|---|---|---|
| Native build | `hook/build.dart` | Android CMake + iOS `.podspec` / SPM |
| Dart load | `@Native` + code asset | `DynamicLibrary.open(...)` per OS |
| CocoaPods / SPM for C | Not needed | Required to bundle the `.so`/framework |
| Status | **Current official recommendation** | Deprecated template |

We originally scaffolded with legacy `plugin_ffi` (Flutter still offered it, and it matched older tutorials). That forced CocoaPods/`ffiPlugin` wiring and did **not** fit an SPM-first app. This package was migrated to **`package_ffi` + build hooks** so it works with modern Flutter apps without plugin platform folders.

Docs: [Bind to native code using FFI](https://docs.flutter.dev/platform-integration/bind-native-code).

## Call flow (v1)

```text
UI isolate
  └─ IsolateImageProcessor.scale/rotate(...) → Completer
        └─ SendPort job → long-lived worker isolate
              ├─ bindings.scale_image(...)   // sync C via @Native
              └─ bindings.rotate_image(...)  // sync C via @Native
                    └─ stb decode / process / write → JPEG path
```

Jobs are **serialized** on one worker. Variants you can add later without changing the C core:

- **A naive:** `Isolate.run` per request (spawn cost each time)
- **A pool:** N long-lived isolates + dispatcher
- **B:** native thread / thread pool + Dart `NativeCallable` callback completing the same `Future` API

## Public API

```dart
final processor = IsolateImageProcessor();

final scaledPath = await processor.scaleImageFile(
  inputPath: '/path/to/photo.png', // or .jpg
  maxWidth: 160,
  maxHeight: 120,
  // outputDirectory: optional; defaults to Directory.systemTemp
);

final rotatedPath = await processor.rotateImageFile(
  inputPath: '/path/to/photo.png',
  degrees: 90, // clockwise: 0, 90, 180, or 270
);

await processor.dispose();
```

Downscale only, aspect preserved, output is JPEG in a temp (or given) folder.

## Native ABI

```c
int scale_image(
  const char* in_path,
  int max_w,
  int max_h,
  const char* out_path,
  char* err_buf,
  int err_buf_len
);
```

`0` = success; non-zero = `ImageProcessorError` (see header). Keep these
synchronous entry points stable if you add a native-async backend later.

Rotation uses the same error contract:

```c
int rotate_image(
  const char* in_path,
  int degrees,
  const char* out_path,
  char* err_buf,
  int err_buf_len
);
```

Both calls execute on the same isolate queue, so operations submitted to one
`IsolateImageProcessor` are serialized.

## stb submodule

[nothings/stb](https://github.com/nothings/stb) is a git submodule at `third_party/stb` (registered in the repo `.gitmodules`). It is not gitignored. This repo stores only the pinned commit — a gitlink — and the stb sources are checked out into that directory.

CI checks it out with `submodules: recursive`. `./scripts/pr_checks.sh` initializes the same path before analyze and test. `git submodule update` restores that recorded commit; it does not follow `master`. To move the pin, check out another commit in the submodule and stage the path from the repo root:

```bash
git -C mobile/packages/image_processor/third_party/stb fetch origin
git -C mobile/packages/image_processor/third_party/stb checkout <commit-or-origin/master>
git add mobile/packages/image_processor/third_party/stb
```

The new SHA is the pin once that change is committed and pushed. Until then, `git submodule update` puts stb back on the previous commit.

Wrapper sources: `src/image_processor.c` / `.h`.

## Regenerate Dart bindings

```bash
cd mobile/packages/image_processor
dart run ffigen --config ffigen.yaml
```

Output: `lib/src/bindings/image_processor_bindings_generated.dart` (`@Native` externals).

The build hook’s `assetName` must stay aligned with that file path (under `lib/`).

## CI / local PR checks

The `packages/image_processor` Actions job checks out the stb submodule, regenerates the ffigen bindings, and fails if `lib/src/bindings/image_processor_bindings_generated.dart` differs. It then runs `dart analyze --fatal-infos` and `dart test`. Those tests compile the C library on the Linux host through the build hook. The job does not build the Android or iOS example.

Locally, `./scripts/pr_checks.sh` initializes the submodule and runs analyze and test for this package along with the other mobile checks. That script does not repeat the ffigen drift check.

## Run the example

```bash
cd mobile/packages/image_processor/example
flutter pub get
flutter run -d <android-or-ios-device>
```

The example copies `assets/sample.png` into app documents, queues a scale and
a 90-degree rotation, and displays all three images.

## Layout

```text
image_processor/
  hook/build.dart      build hook (convention; compiles C via native_toolchain_c)
  src/                 shared C sources
  third_party/stb/     git submodule
  lib/src/             Dart API, isolate queue, @Native bindings
  example/             Flutter demo app (path dependency)
```
