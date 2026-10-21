# Packages

`mobile/` is a pub workspace (`mobile/pubspec.yaml`). Shared kits + `packages/features/*` + `app/` are members. `image_processor/` and `platform_monitor/` stay outside it.

- Features: one package each under `features/` — public `{name}.dart` (entities, use cases, navigation ports); `{name}_ui.dart` (pages + optional feature widgets; not blocs/routes). No `package:app/...`.
- Shared kits (`core`, `ui`, `l10n`, `backend_client`, `local_store`, `app_storage`): no feature entities. DI registration stays in the app.
- Kit test helpers live in `{kit}/testing.dart` (e.g. `package:ui/testing.dart`). Import from `test/` only — not from production `lib/`, and not via `{kit}.dart`.
- `core/` is Dart-only. Cross-feature kit widgets go in `ui/`.

Contract: [Clean architecture](/mobile/app/docs/clean-architecture.md).
