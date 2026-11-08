# Clean Architecture — this app

This app uses **one** architecture: features are modules. A feature’s public API is the entities + use cases other modules need. Repositories are private to the module. Navigation ports are exported only when that feature declares them (caller-owned).

Product features live as **one package per feature** under `mobile/packages/features/`. Shared kits live at `mobile/packages/` root. The app-only bootstrap/shell feature stays under `lib/features/app/`.

```txt
feature public API  =  exported entities + use cases (+ ports if any)  (foo.dart)   // selective
feature UI          =  pages + optional feature widgets               (foo_ui.dart) // optional
feature DI          =  injectable micro-package                       (di/)         // app links
feature private     =  repository interfaces, impls, feature DTOs, unexported domain
```

Inside a feature the folders are still `presentation` → use cases → own repository → `data` → shared service packages. That is how the module is built, not a second set of cross-feature rules.

## Layout

```txt
mobile/
  app/                          # main, flavors, DI, navigation, deep links
    lib/features/app/           # bootstrap / shell only
  packages/
    core/                       # Dart kernel
    ui/                         # PageState, plates, theme, shared widgets (e.g. UserAvatar)
    l10n/                       # ARBs + AppLocalizations
    backend_client/             # ApiClient, realtime, wire DTOs
    local_store/                # LocalStore facade
    app_storage/                # Secure + preferences key-value storage
    app_runtime/                # Process host facts + signals (paths, resume)
    features/                   # one package per product feature
      auth/ users/ posts/ comments/ settings/ reachability/
    analysis_options/ image_processor/ platform_monitor/
```

Nothing depends on `app`. Feature packages do not import each other’s pages or repositories.

## Folders

| Place | Role |
|---|---|
| `packages/features/{name}/` | Feature module: `domain/`, `data/`, public `{name}.dart`, `di/` micro-package. Optional `presentation/` + `{name}_ui.dart` when the feature has UI |
| `lib/features/app/` | App bootstrap / shell (composition root feature; not a package) |
| `packages/ui/` | Shared widgets (`ErrorPlate`, `LoadingPlate`, `UserAvatar`, theme), `PageState` / `PageBloc` / `PageHost` / `RiverpodPage`. Test helpers: `package:ui/testing.dart` |
| `packages/l10n/` | ARBs and generated `AppLocalizations` |
| `packages/backend_client/` | HTTP, sockets, wire DTOs and primitives — not domain entities. Test helpers: `package:backend_client/testing.dart` |
| `packages/local_store/` | Local persistence facade used by feature data. Test helpers: `package:local_store/testing.dart` |
| `packages/app_storage/` | Secure + preferences key-value storage facades |
| `packages/app_runtime/` | Process host facts and signals (documents path, app resume). Distinct from build-time `AppConfig` |
| `lib/navigation/` | GoRouter composition: `createAppRouter`, route classes, auth gate, deep links (stays in app) |
| `lib/di/` | GetIt + injectable. Composition root; loads feature `di/` modules and registers kits / navigation ports |
| `packages/core/` | Dart kernel: `Result`, `AppError`, `ValueState`, `Worker`. No Flutter |

## Allowed dependencies

| From | May use | Must not use |
|---|---|---|
| Presentation | Own use cases + entities, other features’ **public barrels**, other features’ `*_ui.dart` **widgets**, `ui`, `l10n`, `core`, navigation **ports** | `data/`, service package internals, other features’ **pages**, `package:app/...` |
| Domain | `core`, `mk_kit`, Flutter, other features’ **entities** (e.g. `UserId`) | `data/`, services, GetIt lookups, pages, other features’ repositories |
| Data | Own domain, `backend_client` / `local_store` / `app_storage` (and similar), other features’ **use cases + entities** | Other features’ repositories, other features’ `*_ui.dart`, GetIt **lookups** in the constructor body |
| Service packages | `core`, DTO types | Feature entities (`User`, `Post`, `UserId`), use cases, pages |
| `core` package | Dart + async/rxdart/equatable | Flutter, `app/`, GetIt |

Cross-feature **yes**: `PostsRepositoryImpl(ObserveMyUserUseCase)`.  
Cross-feature **no**: `PostsRepositoryImpl(UsersRepository)`.

A 1-line use case is the stable port, not wasted ceremony.

Use-case filenames describe the operation without a redundant `_use_case`
suffix (for example, `sign_in.dart`); class names retain the `UseCase` suffix
(for example, `SignInUseCase`).

Name use cases that return live streams `Observe…UseCase` (for example,
`ObserveSettingsUseCase`) and keep the operation behind `call()`. Reserve
`Get…UseCase` for one-time reads. Do not use `$` suffixes or generic names such
as `getStream()`.

Prefer one typed aggregate stream for cohesive state, such as `AppSettings`,
over one observer per field. Mutations remain explicit operations, such as
`SetThemeModeUseCase`.

## Pages and `*_ui.dart`

Not every feature has UI. Headless modules (e.g. `reachability`) ship `{name}.dart` + `di/` only.

When a feature has pages, they live in `presentation/pages/`. That colocation is the structure; the second barrel is a Dart visibility workaround, not a second module.

- `{name}.dart` — module API: export entities and use cases other modules import. Export navigation ports only if this feature declares them. Intra-feature types stay unexported. No widgets, repositories, or service interfaces.
- `{name}_ui.dart` — when present: pages, and optionally widgets that belong to this feature. Do not export `PageBloc`s or routes.
- Other features’ presentation may import `*_ui.dart` for **widgets**, not to construct or navigate to another feature’s page.
- Pages do not import other features’ **pages**. Navigate via **navigation ports**. Feature packages must not import `package:app/navigation/...`.
- App-wide kit stays in `packages/ui/`. Prefer that for widgets shared across many features; a feature’s own widgets may live on `*_ui.dart`.

The barrel is a convention. The real rule is pages don’t import pages.

## Navigation ports

- Ports are optional public API: only features that need to open another screen declare them. The **caller** owns the port (`OpenSettings` on `users`, `OpenPostComments` on `posts`, `SwitchToCommentsRiverpod` on `comments`, …) and exports it from `{name}.dart`. Features with nothing to open (e.g. `reachability`) omit ports.
- The app’s route classes implement those ports; `NavigationPortsModule` binds port → route in GetIt.
- One route may implement **multiple** ports when callers need distinct types but the same destination (e.g. `CommentsRiverpodRoute` implements both `OpenPostCommentsRiverpod` and `SwitchToCommentsRiverpod`). That is intentional — not a layering smell.
- Presentation calls `getIt<OpenX>()…` (or constructor-injected ports). It must not depend on concrete `*Route` types from the app.

## DI

- GetIt lives at the **composition root**: `main`, `navigation/create_router.dart`, `createBloc()`, injectable constructors in the **app**.
- Features expose `lib/di/` injectable **micro-packages** for the app to link (`externalPackageModulesBefore`). Kits do **not** register themselves; the app owns kit modules (backend, storage, local store) and navigation-port bindings.
- Kit test helpers live in `{kit}/testing.dart` when provided (`ui`, `backend_client`, `local_store`). Import from `test/` / `integration_test/` only — not from production `lib/` or via `{kit}.dart`.
- Repositories and use cases: constructor injection. Do not `getIt<T>()` inside a repository body.
- Page blocs are **not** registered; `PageState.createBloc()` constructs them (page-scoped). **Require** constructor injection of use cases and navigation ports from that factory — do not call `getIt` inside the `PageBloc`. Resolve with `getIt` only in `createBloc()` (and similarly at Riverpod provider/`create` for riverpod pages). One-shot presentation helpers (e.g. likes-subscription widgets) may still call `getIt` at the call site.
- Routes as GetIt lazy singletons are the navigation adapters for now (owned by the app).

## Mapping

Map HTTP DTOs to entities in **feature data**, not in `backend_client`. Wire DTOs stay in `backend_client`. `UserIdDto` stays a wire wrapper with no import of `users.dart`.

## Result

`FutureResult<T>` is `Future<Result<T>>`. `ValueStateHost.fetch` callbacks **complete** with `Result.error(AppError(...))`. `ValueStateHost` turns that into `ValueStateLoadFailed`. A thrown error (or `Future.error`) is also mapped to `ValueStateLoadFailed` via `AppError.from`.

## Review checklist

1. Does a domain/data file import `*_ui.dart` or a barrel that exports pages?
2. Does feature P import feature Q’s **repository**? (illegal)
3. Does feature P import feature Q’s **use case**? (legal; prefer constructor injection)
4. Does a service package import feature entities or mapping extensions onto them?
5. Is GetIt used inside a repository body instead of a constructor parameter?
6. Leftovers (stub / commented-out use cases, etc) may be hygiene warnings only — not CA.
7. Does `*_ui.dart` export blocs or routes? (pages and feature widgets are fine)
8. Does a page import another feature’s **page**? (illegal; navigate via ports. Importing `*_ui.dart` for widgets is fine)
9. Does a feature package import `package:app/...`? (illegal)
10. Does `{name}.dart` export repositories or infra/service types that only the package’s data layer needs? (prefer keep private)
11. Does a `PageBloc` call `getIt` for use cases or navigation ports? (illegal; inject via `createBloc()`. Resolving in `createBloc()` / Riverpod `create` is required)

These are **not** violations: data or presentation calling another feature’s use case; 1-line use cases; `createBloc()` (or Riverpod `create`) resolving use cases / ports with `getIt` and passing them into the bloc; domain use cases using injectable annotations; domain importing Flutter or `mk_kit`; a public barrel that omits entities/use cases only used inside the feature; caller-owned navigation ports (e.g. `OpenSettings` declared by `users` because profile opens settings); one app route implementing several ports for the same screen.
