# App

Composition root only: `main`, flavors, DI, GoRouter / auth gate / deep links, bootstrap/shell under `lib/features/app/`.

Product features: `mobile/packages/features/`. Shared kits: `mobile/packages/` (`core`, `ui`, `l10n`, `backend_client`, `local_store`, `app_storage`, `app_runtime`).

Navigation owns page wiring and auth redirects. Features navigate via **ports** implemented here — not via other features’ pages.

Docs: [Clean architecture](/mobile/app/docs/clean-architecture.md) · [Navigation](/mobile/app/docs/navigation.md) · [Startup](/mobile/app/docs/startup.md) · [Backend client](/mobile/app/docs/backend-client.md)
