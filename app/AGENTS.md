# App

Architecture: features are modules. Public API = entities + use cases (`lib/features/foo/foo.dart`). Repositories are private.

- Cross-feature code depends on use cases, never on another feature’s repository. Data may constructor-inject those use cases.
- `foo_ui.dart` is pages, and optionally that feature’s shared widgets — not blocs or routes. `lib/navigation/` instantiates pages and owns auth redirects; presentation imports route ports under `navigation/routes/`, not other features’ pages.
- Kernel primitives live in the Packages workspace (`core/`, Dart-only). Shared widgets live in `lib/ui/`.

Docs:

- Contract and review checklist: [Clean architecture](./docs/clean-architecture.md)
- Navigation: [Navigation](./docs/navigation.md)
- Startup: [Startup](./docs/startup.md)
