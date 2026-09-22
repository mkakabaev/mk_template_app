# Startup

Process kickoff and leave-splash.

## Pipeline

Ordered by when it runs (not by folder):

1. `main` — `configureDependencies()`, restore device-local settings, `AppRuntime.initialize()` (documents path and other process facts), then `unawaited(DeepLinks.start())` + `StartAppBootstrapUseCase` (cold-start + warm link intake and auth establish kick off in parallel with UI). `AppConfig` is resolved from `--flavor` / `appFlavor` via DI. `AppRuntime` must be initialized before bootstrap so `LocalStore` (pulled in via bootstrap’s DI graph) can read paths synchronously.
2. Bootstrap repo — compose `AuthSessionGate`s → `InitializeAuthSessionUseCase` (restore session / run gates). Completes `established` (`Future<void>`).
3. `runApp` → `/launch` — Launch calls `AuthRouterGate.completeLaunch` (awaits `established` + min splash).
4. Gate — marks UI ready, `DeepLinks.markReady()`, `notifyListeners` → redirects leave `/launch` (session + pending link).

## Session composition

- `AuthSessionGate` — app feature runs other modules’ work before `signedIn` (example: reload user). Auth does not write other features’ caches. Gate list is composed in the bootstrap repo; `StartAppBootstrapUseCase` is kicked from `main`.
- `AuthRouterGate` — `completeLaunch` waits for bootstrap established + min splash, then UI-ready / deep links; session drives redirects after that. Launch only calls `completeLaunch`.

## Ownership

- `main` owns process kickoff (`AppRuntime.initialize`, `DeepLinks.start`, `StartAppBootstrapUseCase`).
- The gate owns leave-splash (`completeLaunch`); do not call it from data / bootstrap.
- Do not fold DeepLinks into the bootstrap repo.
- `AppRuntime` is process runtime (paths, etc.), filled once in `main` before bootstrap. Prefer it over re-resolving `path_provider` in services. Distinct from build-time `AppConfig`.
