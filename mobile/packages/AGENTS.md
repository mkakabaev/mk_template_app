# Packages

`mobile/` is a pub workspace (`mobile/pubspec.yaml`). Shared kits + `packages/features/*` + `app/` are members. `image_processor/` and `platform_monitor/` stay outside it.

- Features: one package each under `features/` — public `{name}.dart` (entities + use cases other modules need; navigation ports only when this feature declares them). Optional `{name}_ui.dart` when the feature has pages/widgets (not blocs/routes). Headless features (e.g. `reachability`) omit the UI barrel. No `package:app/...`.
- Feature DI: `lib/di/` injectable micro-package; the app links it via `externalPackageModulesBefore` (or `After` when a feature `@preResolve`s an app-owned kit such as storage). Kits stay unregistered there — the app owns kit binding.
- Shared kits (`core`, `ui`, `l10n`, `backend_client`, `local_store`, `app_storage`, `app_runtime`): no feature entities. DI registration stays in the app.
- Kit test helpers: `{kit}/testing.dart` when the kit provides fakes/helpers (e.g. `package:ui/testing.dart`, `backend_client`, `local_store`). Import from `test/` / `integration_test/` only — not from production `lib/`, and not via `{kit}.dart`.
- `core/` is Dart-only. Cross-feature kit widgets go in `ui/`.

Contract: [Clean architecture](/mobile/app/docs/clean-architecture.md).
