# Backend client

HTTP and realtime under `lib/services/backend_client/`. Repositories depend on `ApiClient` and `RealtimeClient`. Two stacks share one session and one refresh path.

## Layout

| Place | Role |
|---|---|
| `backend_session.dart` | Live access token, refresh token, and `userId`. Shared by HTTP and sockets |
| `backend_client_config.dart` | `RestAndWinSocketClientConfig` or `GraphqlClientConfig` (`baseUrl`, `realtimeUrl`) |
| `api_client/api_client.dart` | HTTP port. Constructor attaches `refreshCredentials` onto the session |
| `api_client/rest/` | Dio + Retrofit. Bearer interceptor. `@Auth()` marks protected calls |
| `api_client/graphql/` | `graphql` client. Generated operations under `graphql_dtos/`, plus two raw queries |
| `api_client/dtos/` | Wire DTOs. Not feature entities |
| `api_client/error_mapper.dart` | Backend `code` → `MyError` for REST bodies and GraphQL `extensions` |
| `realtime/realtime_client.dart` | Like-subscription port (`likeChanges`, subscribe / unsubscribe) |
| `realtime/web_socket/` | Custom `/ws` JSON protocol |
| `realtime/graphql/` | `graphql-transport-ws` subscriptions |
| `api_client_module.dart`, `realtime_client_module.dart` | Pick the stack from `AppConfig.backendClient` |

`ApiClientModule` and `RealtimeClientModule` are the only switch points. Features do not branch on REST vs GraphQL.

## Which stack

`--dart-define=BACKEND_CLIENT=rest` (default) or `graphql`. `AppConfig.fromFlavor` builds the URLs from `http://127.0.0.1:8000`:

| `BACKEND_CLIENT` | HTTP | Realtime |
|---|---|---|
| `rest` | `http://127.0.0.1:8000` | `ws://127.0.0.1:8000/ws` |
| `graphql` | `http://127.0.0.1:8000/graphql` | `ws://127.0.0.1:8000/graphql` |

`https` becomes `wss`. Login, register, refresh, and the credentials hint are public. Every other HTTP call sends `Authorization: Bearer <access token>`.

## Session

Three different things:

| Type | Owns |
|---|---|
| `BackendSession` | Tokens for this process. `credentials` replays the latest value. `errors` is fatal auth only |
| `AuthSession` | UI state machine (`signedOut`, `establishing`, `signedIn`) |
| Secure storage | Persisted credentials. Auth reads and writes them |

Auth publishes credentials on restore, sign-in, sign-up, and sign-out (`setCredentials`). A refresh publishes from inside `BackendSession`. Auth treats a credentials value it did not publish as a refresh and saves it. `errors` of type `unauthorized` calls `signOut()`.

Bootstrap creates `ApiClient` (through `AuthRepository`) before a socket exists, so `refreshCredentials` is attached before realtime can refresh.

## Refresh

One in-flight refresh for REST, GraphQL, and both sockets. Waiters share that attempt.

1. A bearer call returns `TOKEN_EXPIRED`. REST `_send` and GraphQL `_TokenRefreshLink` call `refreshSession`, then retry the original call once. The refresh call itself does not retry (`_attempt` on REST, `_SkipTokenRefresh` on GraphQL).
2. Success stores the new pair only when the stored refresh token is still the one that was sent. The waiting call then runs with the new access token.
3. A refused refresh (`unauthorized`, `tokenExpired`, `invalidCredentials`) becomes one `unauthorized` on `errors`. Auth signs out once. Offline, network, and other failures leave the session in place.
4. Sign-out or a newer sign-in during the call replaces the refresh token. The response is dropped and `errors` stays quiet. The waiting call fails with `unauthorized` and does not continue under the other session.

Sockets call the same `refreshSession` on a policy-violation close (`1008`) or a GraphQL handshake rejection. A successful refresh reconnects because the credentials listener sees the new access token. A dropped socket that is not an auth rejection reconnects with the current token and does not refresh.

`getCredentialsHint` and `getMyUser` send `?delay=1000` so the backend sleeps. The delay is a zone value and is cleared for the refresh call.

## Realtime

`subscribeUserPosts` / `subscribePostComments` (and the matching unsubscribe) keep a set of scopes. `likeChanges` emits `LikeEventDto`. Sign-out clears subscriptions and closes the socket.

| Stack | Protocol |
|---|---|
| REST | JSON: `likes.subscribe`, `likes.unsubscribe`, `likes.updated` |
| GraphQL | Subscriptions `userPostLikes` and `postCommentLikes` |

## GraphQL documents

Most operations are `.graphql` files under `api_client/graphql/graphql_dtos/`. `build_runner` (`graphql_codegen` in `build.yaml`) writes the matching `.graphql.dart`. `me` and `userPosts` are raw documents inside `GraphqlApi` — samples of a call without codegen. Their `.graphql` files stay so the generated alternative is still produced.

REST DTOs are json_serializable. Retrofit uses `Parser.FlutterCompute`; `retrofit_workers.dart` decodes on a worker isolate.

## Rules

- Repositories map DTOs to entities. This folder does not import feature types (`User`, `Post`, `UserId`).
- A feature does not refresh, attach headers, or persist tokens. Call `ApiClient`; expired access tokens retry inside the client.
- A new HTTP method is added to `ApiClient` and both implementations. Protected REST methods get `@Auth()`. GraphQL operations get a `.graphql` document (or a raw document, following `me` / `userPosts`).
- A new like scope is added to `RealtimeClient` and both socket implementations.
- Error `code` values go through `errorFromApiCode`, not a second mapper.

## Tests

| Test | What it covers |
|---|---|
| `test/services/backend_client/backend_session_test.dart` | One refused refresh signs out once; a late refresh does not restore sign-out or overwrite a newer sign-in |
| `test/services/backend_client/realtime/realtime_client_test.dart` | `/ws` auth rejection refreshes and replays; a drop reconnects without refresh |
| `test/services/backend_client/realtime/graphql_realtime_client_test.dart` | Same for the GraphQL socket |
