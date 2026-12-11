# MK Template App

Flutter learning playground and project template. Use it to explore common mobile stacks side by side, or as a starting point for new apps.

Includes a small sample **backend** (`backend/`) that mocks the APIs the app talks to — REST, GraphQL, and WebSocket — so you can run everything locally.

## Layout

| Path | Role |
| --- | --- |
| `mobile/` | Flutter app + feature packages (Dart workspace) |
| `backend/` | FastAPI mock server (SQLite by default) |

## Stack

**Architecture & state**

- Feature-first Clean Architecture (FFCA) — one package per feature
- Bloc and Riverpod (parallel implementations on selected screens)
- Injectable / GetIt DI
- GoRouter navigation

**Networking**

- REST — Dio + Retrofit
- GraphQL — `graphql` + codegen
- WebSocket — `web_socket_channel`

**Platform & native**

- FFI — `image_processor` (`package_ffi` + build hooks)
- Pigeon — `platform_monitor` (HostApi / FlutterApi / EventChannelApi)

**Local data**

- Drift and Hive (`local_store`)
- Secure / preferences storage (`app_storage`)

**Tooling**

- Dart Pub workspaces
- `build_runner`, flavors, l10n ARBs

**Backend**

- FastAPI, SQLAlchemy, Strawberry GraphQL, JWT auth
