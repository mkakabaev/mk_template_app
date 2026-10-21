---
name: review-clean-architecture
description: Reviews this Flutter app against its feature-module Clean Architecture. Use when the user asks to inspect or review architecture, CA, layering, feature barrels, use cases vs repositories, or the app against its architecture.
---

# Review against this app's CA

1. Read [Clean architecture](/mobile/app/docs/clean-architecture.md) and use **only** that checklist.
2. Trace public barrels (`{name}.dart`), UI barrels (`{name}_ui.dart`), and imports across presentation / domain / data / shared packages (`core`, `ui`, `l10n`, `backend_client`, `local_store`, `app_storage`) / `packages/features/*` / app composition root (`lib/di`, `lib/navigation`, `lib/features/app`).
3. Confirm feature packages never import `package:app/...`, `*_ui.dart` does not export blocs/routes, and cross-feature navigation uses ports.
4. Separate module-boundary breaks from hygiene.
