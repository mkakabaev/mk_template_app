# Backend client

HTTP and realtime under `lib/services/backend_client/`. Repositories depend on `ApiClient` and `RealtimeClient`. Two stacks share one session and one refresh path.

## Layout

| Place                                                   | Role                                                                               |
| ------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `backend_session.dart`                                  | Live access token, refresh token, and `userId`. Shared by HTTP and sockets         |
| `backend_client_config.dart`                            | `RestAndWinSocketClientConfig` or `GraphqlClientConfig` (`baseUrl`, `realtimeUrl`) |
| `api_client/api_client.dart`                            | HTTP port. Constructor attaches `refreshCredentials` onto the session              |
| `api_client/rest/`                                      | Dio + Retrofit. Bearer interceptor. `@Auth()` marks protected calls                |
| `api_client/graphql/`                                   | `graphql` client. Generated operations under `graphql_dtos/`, plus two raw queries |
| `api_client/dtos/`                                      | Wire DTOs. Not feature entities                                                    |
| `lib/services/networking/error_mappers.dart`            | `fromApiCode` / `fromHttpResponse` → `AppError`. Shared with image loading          |
| `realtime/realtime_client.dart`                         | Like-subscription port (`likeChanges`, subscribe / unsubscribe)                    |
| `realtime/web_socket/`                                  | Custom `/ws` JSON protocol                                                         |
| `realtime/graphql/`                                     | `graphql-transport-ws` subscriptions                                               |
| `api_client_module.dart`, `realtime_client_module.dart` | Pick the stack from `AppConfig.backendClient`                                      |

`ApiClientModule` and `RealtimeClientModule` are the only switch points. Features do not branch on REST vs GraphQL.

## Which stack

`--dart-define=BACKEND_CLIENT=rest` (default) or `graphql`. `AppConfig.fromFlavor` builds the URLs from `http://127.0.0.1:8000`:

| `BACKEND_CLIENT` | HTTP                            | Realtime                      |
| ---------------- | ------------------------------- | ----------------------------- |
| `rest`           | `http://127.0.0.1:8000`         | `ws://127.0.0.1:8000/ws`      |
| `graphql`        | `http://127.0.0.1:8000/graphql` | `ws://127.0.0.1:8000/graphql` |

`https` becomes `wss`. Login, register, refresh, and the credentials hint are public. Every other HTTP call sends `Authorization: Bearer <access token>`.

## Device tag

Settings stores an optional device tag in preferences (`settings.device_tag`, empty by default) and writes the same value onto `ClientDeviceTag`. When it is non-empty, REST, GraphQL HTTP, and both socket upgrades send `X-Device-Tag`. The holder strips control characters, trims, and caps the tag at 64 characters. The backend appends it to client addresses in the access log and realtime logs (`127.0.0.1:55391 [kitchen]`). An empty tag leaves those lines unchanged. An open socket keeps the tag from its handshake until the next reconnect.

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

`subscribeUserPosts` / `subscribePostComments` (and the matching unsubscribe) keep a set of scopes. `likeChanges` emits `LikeEventDto`. Both clients listen to `credentials`. A null value (sign-out) clears that set, cancels the reconnect timer, and closes the socket. The same access token while the socket is already up is ignored. Any other credentials value opens.

While the socket is down, subscribe and unsubscribe only edit the set. The next successful open replays it. A generation counter drops work from a socket that sign-out, dispose, or a newer open already replaced. Reconnect and auth-retry both wait 1 second.

### WebSocket (`/ws`)

The upgrade sends `Authorization: Bearer <access token>`. There is no auth message after connect. The server reads that header: a missing or invalid token is accepted and then closed with `1008`. The close reason is the API error code (`NOT_AUTHENTICATED`, `TOKEN_EXPIRED`, `INVALID_TOKEN`). Closing before accept is only a failed HTTP upgrade and looks like a drop.

Client messages are `likes.subscribe` and `likes.unsubscribe` (`scope` plus `userIds` or `postIds`, one message per scope on replay). The server sends `likes.updated` with `items`.

| How the socket ended                                                        | Next step                                                                                                                                                                                                                              |
| --------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ready` throws, stream error, send failure, or any close other than `1008`  | Open again with the current access token. No refresh                                                                                                                                                                                   |
| Close `1008`, during the handshake after `ready` or after the socket was up | `refreshSession`. Success opens from the credentials listener with the new token. Offline, network, or other: retry the refresh, still no socket on the old token. A refused refresh signs out; null credentials leave the socket down |

### GraphQL

`graphql-transport-ws`, with `autoReconnect: false`. The bearer is the `connection_init` payload (`Authorization`), not the upgrade header. A handshake that returns to `notConnected` without having connected is the auth rejection, as are `NOT_AUTHENTICATED`, `INVALID_TOKEN`, and close `4403`. Same refresh, retry, and sign-out rules as `/ws`. A later drop reconnects with the current token. Live data is subscriptions `userPostLikes` and `postCommentLikes`.

## GraphQL documents

Most operations are `.graphql` files under `api_client/graphql/graphql_dtos/`. `build_runner` (`graphql_codegen` in `build.yaml`) writes the matching `.graphql.dart`. `me` and `userPosts` are raw documents inside `GraphqlApi` — samples of a call without codegen. Their `.graphql` files stay so the generated alternative is still produced.

REST DTOs are json_serializable. Retrofit uses `Parser.FlutterCompute`; `retrofit_workers.dart` decodes on a worker isolate.

## Rules

- Repositories map DTOs to entities. This folder does not import feature types (`User`, `Post`, `UserId`).
- A feature does not refresh, attach headers, or persist tokens. Call `ApiClient`; expired access tokens retry inside the client.
- A new HTTP method is added to `ApiClient` and both implementations. Protected REST methods get `@Auth()`. GraphQL operations get a `.graphql` document (or a raw document, following `me` / `userPosts`).
- A new like scope is added to `RealtimeClient` and both socket implementations.
- Error `code` values go through `fromApiCode`, HTTP statuses through `fromHttpResponse`. Both live in `services/networking/error_mappers.dart`.

## Tests

| Test                                                                      | What it covers                                                                                                                    |
| ------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `test/services/backend_client/backend_session_test.dart`                  | One refused refresh signs out once; a late refresh does not restore sign-out or overwrite a newer sign-in                         |
| `test/services/backend_client/realtime/realtime_client_test.dart`         | `/ws` auth rejection refreshes and replays; a drop reconnects without refresh; a `1008` retries refresh while the network is down |
| `test/services/backend_client/realtime/graphql_realtime_client_test.dart` | Same for the GraphQL socket                                                                                                       |
