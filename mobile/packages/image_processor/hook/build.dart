import 'package:hooks/hooks.dart';
import 'package:logging/logging.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    final packageName = input.packageName;
    final cbuilder = CBuilder.library(
      name: packageName,
      // Must match the Dart file that contains `@Native` bindings (path under lib/).
      assetName: 'src/bindings/image_processor_bindings_generated.dart',
      sources: ['src/image_processor.c'],
      includes: [
        'src',
        'third_party/stb',
      ],
    );
    await cbuilder.run(
      input: input,
      output: output,
      logger: Logger('')
        ..level = Level.ALL
        ..onRecord.listen((record) {
          // Build-hook progress; mirrors the official package_ffi template.
          // ignore: avoid_print
          print(record.message);
        }),
    );
  });
}
