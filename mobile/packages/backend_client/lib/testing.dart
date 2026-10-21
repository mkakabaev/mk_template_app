/// Test-only fakes for packages that depend on `backend_client`.
///
/// Import from `test/` / `integration_test/` only — not from production `lib/`.
/// Unused when not imported; tree-shaken out of release app builds.
library;

export 'testing/fake_api_client.dart';
export 'testing/fake_backend_session.dart';
export 'testing/fake_realtime_client.dart';
