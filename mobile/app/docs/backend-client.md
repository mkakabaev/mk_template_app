# Backend client

HTTP and realtime under `packages/backend_client/`. Repositories depend on `ApiClient` and `RealtimeClient`. Two stacks share one session and one refresh path.

## Layout

| Place | Role |
| --- | --- |
| `backend_session.dart` | Live access token, refresh token, and `userId`. Shared by HTTP and sockets |
| `backend_client_config.dart` | `RestAndWinSocketClientConfig` or `GraphqlClientConfig` (`baseUrl`, `realtimeUrl`) |
| `api_client/api_client.dart` | HTTP port. Constructor attaches `refreshCredentials` onto the session |
| `api_client/rest/` | Dio + Retrofit. Bearer interceptor. `@Auth()` marks protected calls |
| `api_client/graphql/` | `graphql` client. Generated operations under `graphql_dtos/`, plus two raw queries |
| `api_client/dtos/` | Wire DTOs. Not feature entities |
| `networking/error_mappers.dart` | `fromApiCode` / `fromHttpResponse` → `AppError` |
| `realtime/realtime_client.dart` | Like-subscription port (`likeChanges`, subscribe / unsubscribe) |
| `realtime/web_socket/` | Custom `/ws` JSON protocol |
| `realtime/graphql/` | `graphql-transport-ws` subscriptions |
| `app/lib/di/backend_client_module.dart` | App DI: picks REST vs GraphQL from `AppConfig.backendClient` |

`BackendClientModule` (in the app) is the only stack switch point. Features do not branch on REST vs GraphQL.

## Which stack

`--dart-define=BACKEND_CLIENT=rest` (default) or `graphql`. Base and realtime URLs come from `AppConfig` (`AppConfig.fromFlavor`); `BackendClientModule` only picks the stack and path:

| `BACKEND_CLIENT` | HTTP                         | Realtime                         |
| ---------------- | ---------------------------- | -------------------------------- |
| `rest`           | config base URL              | same host, path `/ws`            |
| `graphql`        | config base URL + `/graphql` | same host, path `/graphql`       |

`https` becomes `wss`. Login, register, refresh, and the credentials hint are public. Every other HTTP call sends `Authorization: Bearer <access token>`.

## Device tag

Settings stores an optional device tag in preferences (`settings.device_tag`, empty by default) and writes the same value onto `ClientDeviceTag`. When it is non-empty, REST and GraphQL HTTP send `X-Device-Tag`; the `/ws` client sends `deviceTag` on the `auth` frame (GraphQL socket may still send the header when the platform allows). The holder strips control characters, trims, and caps the tag at 64 characters. The backend appends it to client addresses in the access log and realtime logs (`127.0.0.1:55391 [kitchen]`). An empty tag leaves those lines unchanged.

## Session

Three different things:

| Type             | Owns                                                                                         |
| ---------------- | -------------------------------------------------------------------------------------------- |
| `BackendSession` | Tokens for this process. `credentials` replays the latest value. `errors` is fatal auth only |
| `AuthSession`    | UI state machine (`signedOut`, `establishing`, `signedIn`)                                   |
| Secure storage   | Persisted credentials. Auth reads and writes them                                            |

Auth publishes credentials on restore, sign-in, sign-up, and sign-out (`setCredentials`). A refresh publishes from inside `BackendSession`. Auth treats a credentials value it did not publish as a refresh and saves it. `errors` of type `unauthorized` calls `signOut()`.

Bootstrap creates `ApiClient` (through `AuthRepository`) before a socket exists, so `refreshCredentials` is attached before realtime can refresh.

## Refresh

One in-flight refresh for REST, GraphQL, and both sockets. Waiters share that attempt.

1. A bearer call returns `TOKEN_EXPIRED`. REST `_send` and GraphQL `_TokenRefreshLink` call `refreshSession`, then retry the original call once. The refresh call itself does not retry (`_attempt` on REST, `_SkipTokenRefresh` on GraphQL).
2. Success stores the new pair only when the stored refresh token is still the one that was sent. The waiting call then runs with the new access token.
3. A refused refresh (`unauthorized`, `tokenExpired`, `invalidCredentials`) becomes one `unauthorized` on `errors`. Auth signs out once. Offline, network, and other failures leave the session in place.
4. Sign-out or a newer sign-in during the call replaces the refresh token. The response is dropped and `errors` stays quiet. The waiting call fails with `unauthorized` and does not continue under the other session.

Sockets call the same `refreshSession` only for an auth rejection (WebSocket close `1008`, or a GraphQL handshake / auth error). Success stores the new pair; the credentials listener opens the socket with the new access token. A refused refresh signs out and the socket stays down. Offline, network, and other refresh failures retry that refresh and do not open on the old token. Any other drop reconnects with the current token and does not refresh.

`getCredentialsHint` and `getMyUser` send `?delay=1000` so the backend sleeps. The delay is a zone value and is cleared for the refresh call.

## Realtime

`subscribeUserPosts` / `subscribePostComments` (and the matching unsubscribe) keep a set of scopes. `likeChanges` emits `LikeEventDto`. Both clients listen to `credentials`. A null value (sign-out) clears that set, cancels reconnect, and closes the socket.

While the socket is down, subscribe and unsubscribe only edit the set. The next successful open replays it. A generation counter drops work from a socket that sign-out, dispose, or a newer open already replaced.

Both socket clients take an optional `appResumed` stream (wired from `AppRuntime.resumed` in app DI). Production realtime URLs should be `wss://` (`ws://` is for local only).

### WebSocket (`/ws`)

Browser-safe: the upgrade has **no** `Authorization` header (`WebSocketChannel.connect`). After accept, the client sends `{ "type": "auth", "authorization": "Bearer <access>", "deviceTag": "<optional>" }`. The server replies `{ "type": "auth.ok" }` or closes with **`4001`** and reason `NOT_AUTHENTICATED` | `TOKEN_EXPIRED` | `INVALID_TOKEN`. The server stores `user_id` + `expires_at` (JWT `exp`); a 60s sweeper closes expired sockets with `4001` / `TOKEN_EXPIRED`. Later `auth` on the same socket refreshes `expires_at` (same user) without subscribe replay.

Client messages after auth: `likes.subscribe` / `likes.unsubscribe` (`scope` plus `userIds` or `postIds`). The server sends `likes.updated` with `items`.

`WebSocketConnectionLifecycle` owns reconnect backoff (exponential + jitter, cap 30s) and debounced resume. Resume always reopens while a session exists — a ready flag does not mean the TCP path is still live after background / network flaps.

| Credentials / socket event | Next step |
| --- | --- |
| Same `userId`, new access token, socket ready | In-place `auth` (no reconnect, no subscribe replay) |
| New `userId`, or not ready | Full open → `auth` → replay |
| Close `4001` + `TOKEN_EXPIRED` / `INVALID_TOKEN` (or empty reason) | `refreshSession`; success opens via credentials; network/other retries refresh with backoff; refused refresh signs out |
| Close `4001` + `NOT_AUTHENTICATED` | Reconnect with current token (backoff) — server auth-wait timeout, not a bad token |
| Other drop / `ready` / connect failure | Reconnect with current token (backoff) |
| `appResumed` while token set | Debounced full open → `auth` → replay (even if previously ready) |

### GraphQL

`graphql-transport-ws`, with `autoReconnect: false`. The bearer is the `connection_init` payload (`Authorization`), not the upgrade header. A handshake that returns to `notConnected` without having connected is the auth rejection, as are `NOT_AUTHENTICATED`, `INVALID_TOKEN`, and close `4403`. Same refresh, retry, and sign-out rules as `/ws`. A later drop reconnects with the current token. Live data is subscriptions `userPostLikes` and `postCommentLikes`.

## GraphQL documents

Most operations are `.graphql` files under `api_client/graphql/graphql_dtos/`. `build_runner` in `packages/backend_client` (`graphql_codegen` in its `build.yaml`) writes the matching `.graphql.dart`. `me` and `userPosts` are raw documents inside `GraphqlApi` — samples of a call without codegen. Their `.graphql` files stay so the generated alternative is still produced.

REST DTOs are json_serializable. Retrofit uses `Parser.FlutterCompute`; `retrofit_workers.dart` decodes on a worker isolate.

## Rules

- Repositories map DTOs to entities. This folder does not import feature types (`User`, `Post`, `UserId`).
- A feature does not refresh, attach headers, or persist tokens. Call `ApiClient`; expired access tokens retry inside the client.
- A new HTTP method is added to `ApiClient` and both implementations. Protected REST methods get `@Auth()`. GraphQL operations get a `.graphql` document (or a raw document, following `me` / `userPosts`).
- A new like scope is added to `RealtimeClient` and both socket implementations.
- Error `code` values go through `fromApiCode`, HTTP statuses through `fromHttpResponse`. Both live in `networking/error_mappers.dart` (exported from `backend_client`).

## Tests

Under `packages/backend_client/test/`:

| Test | What it covers |
| --- | --- |
| `backend_session_test.dart` | One refused refresh signs out once; a late refresh does not restore sign-out or overwrite a newer sign-in |
| `realtime/realtime_client_test.dart` | `/ws` `auth` + `4001` refresh/replay; `NOT_AUTHENTICATED` reconnects without refresh; in-place re-auth; drop reconnects; resume no-op |
| `realtime/websocket_connection_lifecycle_test.dart` | Backoff, resume debounce, no-op without session |
| `realtime/graphql_realtime_client_test.dart` | Same for the GraphQL socket |
