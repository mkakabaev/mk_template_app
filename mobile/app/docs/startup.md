# Startup

Process kickoff and leave-splash.

## Pipeline

Ordered by when it runs (not by folder):

1. `main` — logging and analytics, then `await configureDependencies()` (GetIt init is async once external package modules / `@preResolve` factories are awaited; that includes `AppRuntime.initialize` for documents path and the lifecycle observer, and settings restore from preferences), then `unawaited(DeepLinks.start())` + `StartAppBootstrapUseCase` (cold-start + warm link intake and auth establish kick off in parallel with UI). `runApp` wraps `App` in `ProviderScope`. `AppConfig` is resolved from `--flavor` / `appFlavor` via DI. `AppRuntime` is ready before bootstrap so `LocalStore` (pulled in via bootstrap’s DI graph) can read paths synchronously. Settings are hydrated before resolve so the first frame sees the stored theme.
2. Bootstrap repo — start `WaitForReachabilityUseCase` and `InitializeAuthSessionUseCase` together, then await both. The auth gate list is `user_info` (`ReloadMyUserUseCase`). A network failure that still has a cached profile does not fail establish. Completes `established` (`Future<void>`).
3. `runApp` → `/launch` — Launch calls `AuthRouterGate.completeLaunch` (awaits `established` + min splash).
4. Gate — marks UI ready, `DeepLinks.markReady()`, `notifyListeners` → redirects leave `/launch` (session + pending link).

## Session composition

- `AuthSessionGate` — the app bootstrap feature (`lib/features/app/`) runs other modules’ work before `signedIn` (reload the signed-in user). Auth does not write other features’ caches. Gate list is composed in the bootstrap repo; `StartAppBootstrapUseCase` is kicked from `main`. Reachability is waited on beside those gates, not inside one.
- `AuthRouterGate` — `completeLaunch` waits for bootstrap established + min splash, then UI-ready / deep links; session drives redirects after that. Launch only calls `completeLaunch`.

## Ownership

- `main` owns process kickoff (`DeepLinks.start`, `StartAppBootstrapUseCase`). Kit / feature prep that must finish before resolve (e.g. `AppRuntime`, settings hydrate) uses `@preResolve` in DI, not a second call from `main`.
- The gate owns leave-splash (`completeLaunch`); do not call it from data / bootstrap.
- Do not fold DeepLinks into the bootstrap repo.
- `AppRuntime` (`packages/app_runtime`) is process runtime: one-shot host facts (paths) plus live signals (`resumed`). Initialized during `configureDependencies` via `AppRuntimeModule`. Prefer it over re-resolving `path_provider` or observing `WidgetsBinding` in kits. Distinct from build-time `AppConfig`.
- Feature micro-packages that `@preResolve` app kits (settings needs `PreferencesStorage` / `ClientDeviceTag`) go in `externalPackageModulesAfter`. Lazy feature modules stay in `externalPackageModulesBefore`.
