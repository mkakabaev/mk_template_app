import 'dart:async';

import 'package:core/core.dart';
import 'package:dio/dio.dart';

import 'package:app/di/di.dart';
import 'package:app/flavors.dart';

import 'dtos/dtos.dart';
import 'retrofit/auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

export 'dtos/dtos.dart';
export 'retrofit/retrofit_workers.dart' show initApiWorkers;

/// Zone key used by [ApiClient._sendRequest] so any call can opt into backend `?delay=`.
const _delayMillisecondsZoneKey = #apiClientDelayMilliseconds;

typedef ApiClientCredentials = ({
  String token,
  String refreshToken,
  int userId, // Not required for the API, but just as a demonstration of external data passed to the client
});

/// A single transport attempt: the mapped [Result] plus the failed route's [Auth.refreshOnExpiry].
typedef _Attempt<T> = ({Result<T> result, bool refreshOnExpiry});

///
/// The app's API client — public and authorized calls alike.
///
/// There is no separate authorized client: which routes need a token is declared per endpoint with
/// [Auth] in [RestClient], and the interceptor below attaches the header for those routes only.
///
@LazySingleton()
class ApiClient {
  late final RestClient _client;
  final _dio = Dio();
  final _errorSubject = PublishSubject<MyError>();
  final _refreshedCredentialsSubject = PublishSubject<ApiClientCredentials>();

  ApiClientCredentials? _credentials;

  ApiClient() {
    _dio.options.baseUrl = F.apiBaseUrl;
    _dio.transformer = RetrofitWorkerBridgeTransformer();
    // dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    // _dio.interceptors.add(PrettyDioLogger());
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final delay = Zone.current[_delayMillisecondsZoneKey];
          if (delay is int && delay > 0) {
            options.queryParameters['delay'] = delay;
          }

          if (options.authMode == AuthMode.bearer) {
            final credentials = _credentials;
            if (credentials == null) {
              // An @Auth() route without a session. Reject here rather than sending the request
              // anonymously and reporting the backend's 401 as the cause.
              handler.reject(DioException(requestOptions: options, error: MyError.unauthorized('Not authenticated')));
              return;
            }
            options.headers['Authorization'] = 'Bearer ${credentials.token}';
          }

          handler.next(options);
        },
      ),
    );
    _client = RestClient(_dio);
  }

  // ------------------------------------------------------------------------------------------------
  // Session

  /// Errors of every request, public and authorized alike. This is currently used to attach the Auth
  /// feature to catch broken auth session; it filters for [MyErrorType.unauthorized], which only
  /// [Auth] routes can produce.
  Stream<MyError> get errors => _errorSubject.stream;

  /// This is currently used to attach the Auth feature to save broken auth session
  Stream<ApiClientCredentials> get refreshedCredentials => _refreshedCredentialsSubject.stream;

  void setCredentials(ApiClientCredentials? credentials) {
    _credentials = credentials;
  }

  // ------------------------------------------------------------------------------------------------
  // Endpoints

  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) =>
      _sendRequest((restClient) => restClient.signIn(request));

  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) =>
      _sendRequest((restClient) => restClient.register(request));

  FutureResult<CredentialsHintDto> getCredentialsHint() =>
      _sendRequest((restClient) => restClient.getCredentialsHint());

  FutureResult<UserDto> getMyUser() => _sendRequest(
    (restClient) => restClient.getMyUser(),
    delayMilliseconds: 1000, // simulate real network latency via backend ?delay=
  );

  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) =>
      _sendRequest((restClient) => restClient.getPostsForUser(userId: userId.value));

  FutureResult<CommentsDto> getPostComments({required int postId}) =>
      _sendRequest((restClient) => restClient.getPostComments(postId: postId));

  // ------------------------------------------------------------------------------------------------
  // Transport

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append DummyJSON-style `?delay=`
  /// so the backend sleeps before responding (any route).
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor, and an expired token
  /// is refreshed and the call repeated once — see [Auth.refreshOnExpiry]. A refused refresh ends the
  /// session; [MyErrorType.offline], [MyErrorType.network], or a non-auth server failure fails only
  /// this request and keeps the session.
  FutureResult<T> _sendRequest<T>(Future<T> Function(RestClient client) requestBody, {int? delayMilliseconds}) async {
    final attempt = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);
    var result = attempt.result;

    if (result.isError && result.requiredError.type == MyErrorType.tokenExpired && attempt.refreshOnExpiry) {
      final tokenRefreshingResult = await _refreshToken();
      if (tokenRefreshingResult.isError) {
        final refreshError = tokenRefreshingResult.requiredError;
        if (refreshError.type case MyErrorType.offline || MyErrorType.network || MyErrorType.other) {
          // Offline, timeout, or a non-auth server failure (5xx): the refresh token may still be
          // good, so fail only this request and leave the session alone. The next call retries it.
          return Result<T>.error(refreshError);
        }

        // The server refused to refresh — the session cannot be recovered. Normalized to
        // unauthorized so the Auth feature clears it and shows the sign-in page.
        final error = MyError.unauthorized(refreshError.message);
        _errorSubject.add(error);
        return Result<T>.error(error);
      }

      // Retry the original request, now with the refreshed credentials
      result = (await _attempt(requestBody, delayMilliseconds: delayMilliseconds)).result;
    }

    if (result.isError) {
      _errorSubject.add(result.requiredError);
    }
    return result;
  }

  /// One trip through Dio. Reports back whether the failed route opted into token refreshing, which
  /// travels with the request and so is readable from the [DioException] it produced.
  Future<_Attempt<T>> _attempt<T>(Future<T> Function(RestClient client) requestBody, {int? delayMilliseconds}) async {
    try {
      final Future<T> future;
      if (delayMilliseconds != null) {
        future = runZoned(() => requestBody(_client), zoneValues: {_delayMillisecondsZoneKey: delayMilliseconds});
      } else {
        future = requestBody(_client);
      }
      return (result: Result.value(await future), refreshOnExpiry: false);
    } catch (e) {
      final refreshOnExpiry = e is DioException && e.requestOptions.refreshOnExpiry;
      return (result: Result<T>.error(_parseError(e)), refreshOnExpiry: refreshOnExpiry);
    }
  }

  // ...
  // ignore: avoid-unnecessary-futures
  FutureResult<void> _refreshToken() async {
    // Persist refreshToken on credentials so this stub can call POST /auth/refresh later.
    // ... refresh the token and then deliver the result to the caller
    // ... setCredentials(...)
    // ... _refreshedCredentialsSubject.add(credentials)
    //
    // Reported as unauthorized (not a transport failure) because there is no recovery path at all:
    // this ends the session rather than failing a single request.
    return Result.error(
      MyError.unauthorized('Token expired and there is no refreshing procedure implemented yet. Sign in again'),
    );
  }

  // Any error is possible here
  // ignore: avoid-dynamic
  MyError _parseError(dynamic e) {
    if (e is DioException) {
      // An interceptor rejected the request with a domain error of its own (missing credentials).
      final rejection = e.error;
      if (rejection is MyError) {
        return rejection;
      }

      // The request was made and the server responded with a status code
      // that falls out of the range of 2xx and is also not 304.
      // We will try to parse is as the legal the error message from the server first
      final response = e.response;
      if (response != null) {
        MyError error;
        try {
          final raw = unwrapBridgedResponseData(response.data);
          final ErrorDto(:code, :message) = ErrorDto.fromJson(raw as Map<String, dynamic>);
          switch (code) {
            case 'TOKEN_EXPIRED':
              error = MyError(message, type: MyErrorType.tokenExpired);
            case 'INVALID_CREDENTIALS':
              error = MyError.invalidCredentials(message);
            case 'NOT_AUTHENTICATED':
            case 'INVALID_TOKEN':
              error = MyError.unauthorized(message);
            default:
              error = MyError(message);
          }
        } catch (respException) {
          error = MyError.from(respException);
        }
        return error;
      }

      // No response: classify the transport failure so callers (and refresh) can keep the session.
      final originalMessage = e.message;
      return switch (e.type) {
        DioExceptionType.connectionError => MyError.offline(originalMessage ?? 'No connection'),
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.badCertificate ||
        DioExceptionType.unknown => MyError.network(originalMessage ?? 'Network error'),
        _ => originalMessage == null ? MyError.from(e) : MyError(originalMessage),
      };
    }

    // Something happened in setting up or sending the request that triggered an Error
    // Should never happen because Dio throws only DioException objects bu just in case
    assert(false, "Unexpected error from Dio: $e");
    return MyError.from(e);
  }
}
