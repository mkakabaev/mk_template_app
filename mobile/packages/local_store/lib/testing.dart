/// Test-only fakes for packages that depend on `local_store`.
///
/// Import from `test/` / `integration_test/` only — not from production `lib/`.
/// Unused when not imported; tree-shaken out of release app builds.
library;

export 'testing/fake_local_store.dart';
