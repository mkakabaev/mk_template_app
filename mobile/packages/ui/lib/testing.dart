/// Test-only helpers for packages that depend on `ui`.
///
/// Import from `test/` / `integration_test/` only — not from production `lib/`.
/// Unused when not imported; tree-shaken out of release app builds.
library;

export 'testing/load_fonts.dart';
export 'testing/recording_page_host.dart';
export 'testing/test_provider_scope.dart';
