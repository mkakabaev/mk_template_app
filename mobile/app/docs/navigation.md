# Navigation

GoRouter composition under `lib/navigation/`.

## Layout

| Place | Role |
|---|---|
| `navigation/router.dart` | `createAppRouter()` — assembles the GoRouter tree and wires pages |
| `navigation/routes/*.dart` | Typed route ports (`PostsRoute`, `SignInRoute`, …), GetIt lazy singletons |
| `navigation/auth_router_gate.dart` | Top-level auth redirect + `refreshListenable`; `completeLaunch` leaves splash |
| `navigation/deep_links.dart` | `mk-app://` → location; holds pending links until `completeLaunch` |
| `navigation/my_route.dart` (+ extras / transitions) | Typed `go` / `push`, presentation via `MyRouteExtra` / `MyRoutePresentation` |

## Rules

- Route classes instantiate pages (import `*_ui.dart`). Presentation imports only the **route port** it needs, not `router.dart`.
- Do not put routes on `*_ui.dart`.
- Auth destinations (sign-in vs home vs pending deep link) are owned by `AuthRouterGate`, not by page blocs after login/logout.
- `HomeRoute` (`path: '/'`) is a **redirect-only** alias to the first tab (`PostsRoute`). Its builder must never run; `HomeRoute.go()` calls `PostsRoute.go()` directly. The real chrome is `StatefulShellRoute` → `HomePage`.
- DeepLinks starts in `main` and holds until `AuthRouterGate.completeLaunch`; the gate owns post-launch redirects.

## Deep links

Scheme: `mk-app`. The URI path matches the GoRouter map (`lib/navigation/routes/`).

`mk-app://posts/12/comments` → `/posts/12/comments`. Triple-slash `mk-app:///posts` works too.

The app must be **fully rebuilt** (not hot-restarted) after scheme / manifest changes. Signed-out users who open a protected link are sent to sign-in; the link opens after login (held for 5 minutes).

### iOS Simulator

```bash
xcrun simctl openurl booted 'mk-app://posts'
xcrun simctl openurl booted 'mk-app://posts/12/comments'
xcrun simctl openurl booted 'mk-app://user-profile'
xcrun simctl openurl booted 'mk-app://sign-in'
xcrun simctl openurl booted 'mk-app://sign-up'
```

### Android emulator

```bash
adb shell am start -a android.intent.action.VIEW -d 'mk-app://posts'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://posts/12/comments'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://user-profile'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://sign-in'
adb shell am start -a android.intent.action.VIEW -d 'mk-app://sign-up'
```
