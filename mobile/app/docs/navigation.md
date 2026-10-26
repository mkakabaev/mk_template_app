# Navigation

GoRouter composition under `lib/navigation/`.

## Layout

| Place | Role |
|---|---|
| `navigation/create_router.dart` | `createAppRouter()` — assembles the GoRouter tree and wires pages |
| `navigation/router.dart` | `AppRouter` — `GoRouter` subclass (`initialLocation`, `refreshListenable`, `overridePlatformDefaultLocation`, no-op `RouteExtraCodec`) |
| `navigation/routes/*.dart` | Typed route ports (`PostsRoute`, `SignInRoute`, …), GetIt lazy singletons. `*+riverpod.dart` is the comparison counterpart |
| `navigation/auth_router_gate.dart` | Top-level auth redirect + `refreshListenable`; `completeLaunch` leaves splash |
| `navigation/deep_links.dart` | `mk-app://` → location; holds pending links until `completeLaunch` |
| `navigation/route.dart` | `AppRoute`: typed `performGo` / `performPush`. `ParameterlessRoute` adds `go()`. Re-exports `NavPresentation` / `NavTransition` from `ui` |
| `navigation/route_extra.dart` | `RouteExtra` — optional transition, `fullscreenDialog`, and data on `state.extra` |
| `navigation/transition_page.dart` | `NavTransitionPage` — builds pages from `NavPresentation`, overridden by `RouteExtra` |
| `packages/ui/.../navigation.dart` | `NavPresentation` / `NavTransition` — shared with feature navigation ports |
| `navigation/analytics_navigation_tracker.dart` | `Analytics.screen` for `AppRoute`s with `trackAnalytics` (launch and home are off) |

## Rules

- Route classes instantiate pages (import feature `*_ui.dart`) and **implement** navigation ports declared by feature packages (`OpenSignIn`, `OpenPostComments`, …). `NavigationPortsModule` binds port → route in GetIt.
- Feature presentation navigates via those **ports** (`getIt<OpenX>()…`), not via concrete `*Route` types or `create_router.dart`. Feature packages must not import `package:app/navigation/...`.
- Do not put routes on `*_ui.dart`. Ports live on the feature’s public `{name}.dart` barrel (caller-owned).
- One route may implement **multiple** ports when callers need distinct GetIt types but share one destination. Example: `CommentsRiverpodRoute` implements `OpenPostCommentsRiverpod` (from riverpod posts) and `SwitchToCommentsRiverpod` (from BLoC comments). That is OK — keep separate ports so each caller stays typed to its own intent.
- Auth destinations (sign-in vs home vs pending deep link) are owned by `AuthRouterGate`, not by page blocs after login/logout.
- `HomeRoute` (`path: '/'`) is a **redirect-only** alias to the first tab (`PostsRoute`). Its builder must never run; `HomeRoute.go()` calls `PostsRoute.go()` directly. The real chrome is `StatefulShellRoute` → `HomePage`.
- DeepLinks starts in `main` and holds until `AuthRouterGate.completeLaunch`; the gate owns post-launch redirects.
- `performPush` refuses a shell route when that shell is already underneath another pushed page (`pushReentersShell`). That navigation goes to the bad-route handler instead of building a second shell page with the same key.
- Riverpod comparison routes (`/sign-in-riverpod`, `/posts-riverpod`, `/settings-riverpod`, and nested `…/comments` under posts-riverpod) sit beside the BLoC routes. `ComparisonAppBar` shows the jump when `--dart-define=RIVERPOD_PAGES=true`.

## Deep links

Scheme: `mk-app`. The URI path matches the GoRouter map (`lib/navigation/routes/`).

`mk-app://posts/12/comments` → `/posts/12/comments`. Triple-slash `mk-app:///posts` works too.

`DeepLinks.start` reads the cold-start URI (`DeepLinkSource.getInitialLink`) before
subscribing to warm links (`uriLinkStream`). If the stream re-emits that same URI, the
first duplicate is skipped once. Launch still begins on `/launch`
(`overridePlatformDefaultLocation`); DeepLinks holds the location until
`AuthRouterGate.completeLaunch` / `markReady`.

The app must be **fully rebuilt** (not hot-restarted) after scheme / manifest changes. Signed-out users who open a protected link are sent to sign-in; the link opens after login (held for 5 minutes).

### Automated tests

| Layer | What it covers | Command |
|---|---|---|
| Unit | Parsing, TTL, hold/open with `FakeDeepLinkSource` | `flutter test test/navigation/deep_links_test.dart` |
| Widget | Signed-out warm link → sign-in → comments (fake source) | `flutter test test/navigation/deep_link_flow_test.dart` |
| Integration | Host `adb` / `simctl` → `app_links` → signed-out hold → fake sign-in → comments | see below |

Warm integration smoke (Android device/emulator or **iOS Simulator**, **dev** flavor). The on-device test waits for a host-opened link — do **not** run `flutter test integration_test/…` alone:

```bash
flutter devices
integration_runners/suites/deep_link_warm.sh <device-id>
integration_runners/run_suites.sh <device-id> deep_link_warm   # same suite, via suites.list
```

The script starts the integration test with `--dart-define=DEEP_LINK_FROM_HOST=true`, waits for the `DEEP_LINK_WARM_TEST_READY` log line, then opens `mk-app://posts/12/comments` via `adb` (Android) or `simctl openurl` (iOS Simulator). No MethodChannel / test hook in the app. No backend — auth/comments use test fakes.

Host helpers (platform detection, `adb` / `simctl`, marker wait) live in `integration_runners/integration_lib.sh`. Another suite is a line in `integration_runners/suites.list` (`integration_test/*.dart`, or a short `suites/*.sh` that sources `integration_lib.sh`). Manual GitHub run on an Android emulator: [Android integration](/docs/github-android-integration.md).

Optional env: `FLAVOR=dev` (default), `DEEP_LINK_URI=mk-app://…`.

**Why not Patrol?** Patrol would open URLs from the host on Android and iOS without a shell script, and is a fine later upgrade. It was skipped for this slice to avoid a new native test stack for a single smoke: classic `integration_test` + host `adb`/`simctl` is enough, unit/widget tests already cover hold → sign-in → navigate, and swapping later stays small (one thin integration file).

### iOS Simulator (manual)

```bash
xcrun simctl openurl booted 'mk-app://posts'
xcrun simctl openurl booted 'mk-app://posts/12/comments'
xcrun simctl openurl booted 'mk-app://users'
xcrun simctl openurl booted 'mk-app://users/1/posts'
xcrun simctl openurl booted 'mk-app://user-profile'
xcrun simctl openurl booted 'mk-app://sign-in'
xcrun simctl openurl booted 'mk-app://sign-up'
```

### Android emulator / device (manual)

```bash
adb shell am start -a android.intent.action.VIEW -d 'mk-app://posts'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://posts/12/comments'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://users'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://users/1/posts'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://user-profile'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://sign-in'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://sign-up'
```
