# App

Architecture: features are modules. Public API = entities + use cases (`lib/features/foo/foo.dart`). Repositories are private.

- Cross-feature code depends on use cases, never on another feature’s repository. Data may constructor-inject those use cases.
- `foo_ui.dart` is pages, and optionally that feature’s shared widgets — not blocs or routes. The router instantiates pages; other features may import the barrel for widgets. Pages navigate via routes, not by importing other pages.
- Kernel primitives live in the Packages workspace (`core/`, Dart-only). Shared widgets live in `lib/ui/`.

Contract and review checklist: [docs/clean-architecture.md](docs/clean-architecture.md).
