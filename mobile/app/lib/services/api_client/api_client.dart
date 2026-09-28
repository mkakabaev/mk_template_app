import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:core/core.dart';

import 'dtos/dtos.dart';
import 'retrofit/auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

export 'dtos/dtos.dart';

/// Zone key used by [ApiClient._sendRequest] so any call can opt into backend `?delay=`.
const _delayMillisecondsZoneKey = #apiClientDelayMilliseconds;

typedef ApiClientCredentials = ({
  String token,
  String refreshToken,
  String userId, // Not required for the API, but just as a demonstration of external data passed to the client
});

///
/// The app's API client — public and authorized calls alike.
///
@LazySingleton()
class ApiClient {
  late final RestClient _client;
  final _dio = Dio();
  final _errorSubject = PublishSubject<MyError>();
  final _credentialsSubject = BehaviorSubject<ApiClientCredentials?>.seeded(null);

  FutureResult<void>? _refreshing;

  ApiClient(AppConfig config) {
    _dio.options.baseUrl = config.apiBaseUrl;
    // TEMP: do not treat 4xx/5xx as DioException.badResponse.
    // _dio.options.validateStatus = (_) => true;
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
            final credentials = _credentialsSubject.value;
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

  @visibleForTesting
  Future<void> dispose() async {
    await _errorSubject.close();
    await _credentialsSubject.close();
  }

  // ------------------------------------------------------------------------------------------------
  // Session

  Stream<MyError> get errors => _errorSubject.stream;

  @visibleForTesting
  void emitError(MyError error) => _errorSubject.add(error);

  /// Latest session, including `null` after sign-out. Replays the current value to new listeners.
  Stream<ApiClientCredentials?> get credentials => _credentialsSubject.stream;

  ApiClientCredentials? get currentCredentials => _credentialsSubject.value;

  void setCredentials(ApiClientCredentials? credentials) => _credentialsSubject.add(credentials);

  /// Refreshes the access token and publishes the new credentials.
  ///
  /// A refused refresh is emitted on [errors] as [MyErrorType.unauthorized], which ends the session.
  /// Offline, timeout, and other server failures leave the session in place.
  FutureResult<void> refreshSession() async {
    final result = await _refreshToken();
    if (result.isError) {
      return Result.error(_failedRefresh(result.requiredError));
    }
    return result;
  }

  // ------------------------------------------------------------------------------------------------
  // Endpoints

  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) =>
      _sendRequest((restClient) => restClient.signIn(request));

  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) =>
      _sendRequest((restClient) => restClient.register(request));

  FutureResult<CredentialsHintDto> getCredentialsHint() =>
      _sendRequest((restClient) => restClient.getCredentialsHint(), delayMilliseconds: 1000);

  FutureResult<UsersDto> getUsers() => _sendRequest((restClient) => restClient.getUsers());

  FutureResult<UserDto> getMyUser() => _sendRequest((restClient) => restClient.getMyUser(), delayMilliseconds: 1000);

  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) =>
      _sendRequest((restClient) => restClient.getPostsForUser(userId: userId.value));

  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) =>
      _sendRequest((restClient) => restClient.getPostComments(postId: postId.value));

  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId}) =>
      _sendRequest((restClient) => restClient.togglePostLike(postId: postId.value));

  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId}) =>
      _sendRequest((restClient) => restClient.toggleCommentLike(commentId: commentId.value));

  // ------------------------------------------------------------------------------------------------
  // Transport

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append `?delay=` so the backend sleeps before responding.
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor. An expired access
  /// token is refreshed via public `POST /auth/refresh` and the call is repeated once. A refused
  /// refresh ends the session; [MyErrorType.offline], [MyErrorType.network], or a non-auth server
  /// failure fails only this request and keeps the session.
  FutureResult<T> _sendRequest<T>(Future<T> Function(RestClient client) requestBody, {int? delayMilliseconds}) async {
    var result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);

    if (result.isError && result.requiredError.type == MyErrorType.tokenExpired) {
      final tokenRefreshingResult = await _refreshToken();
      if (tokenRefreshingResult.isError) {
        return Result<T>.error(_failedRefresh(tokenRefreshingResult.requiredError));
      }

      // Retry the original request, now with the refreshed credentials
      result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);
    }

    if (result.isError) {
      emitError(result.requiredError);
    }
    return result;
  }

  /// One trip through Dio. Refresh uses this directly so an expired refresh token
  /// cannot recurse into another refresh.
  FutureResult<T> _attempt<T>(Future<T> Function(RestClient client) requestBody, {int? delayMilliseconds}) async {
    try {
      final Future<T> future;
      if (delayMilliseconds != null) {
        future = runZoned(() => requestBody(_client), zoneValues: {_delayMillisecondsZoneKey: delayMilliseconds});
      } else {
        future = requestBody(_client);
      }
      return Result.value(await future);
    } catch (e, st) {
      return Result<T>.error(_parseError(e), st);
    }
  }

  /// Offline, timeout, or a non-auth server failure keeps the session. A refused refresh is
  /// unauthorized so the Auth feature clears it and shows the sign-in page.
  MyError _failedRefresh(MyError refreshError) {
    if (refreshError.type case MyErrorType.offline || MyErrorType.network || MyErrorType.other) {
      return refreshError;
    }
    final error = MyError.unauthorized(refreshError.message);
    emitError(error);
    return error;
  }

  FutureResult<void> _refreshToken() {
    final inFlight = _refreshing;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _refreshTokenOnce();
    _refreshing = future;
    return future.whenComplete(() {
      if (identical(_refreshing, future)) {
        _refreshing = null;
      }
    });
  }

  FutureResult<void> _refreshTokenOnce() async {
    final credentials = _credentialsSubject.value;
    final refreshToken = credentials?.refreshToken ?? '';
    if (credentials == null || refreshToken.isEmpty) {
      return Result.error(MyError.unauthorized('Not authenticated'));
    }

    final result = await _attempt((client) => client.refresh(RefreshTokenRequestDto(refreshToken: refreshToken)));
    if (result.isError) {
      return Result.error(result.requiredError);
    }

    final dto = result.requiredValue;
    setCredentials((token: dto.token, refreshToken: dto.refreshToken, userId: dto.userId));
    return Result.value(null);
  }

  // Any error is possible here
  // ignore: avoid-dynamic
  MyError _parseError(dynamic e) {
    if (e is DioException) {
      // An interceptor rejected the request with a domain error of its own (missing credentials, for instance).
      final rejection = e.error;
      if (rejection is MyError) {
        return rejection;
      }

      // Note: this code is valid only then Dio raises exception for http status code
      // (configured in _dio.options.validateStatus, enabled bu default)
      // The request was made and the server responded with a status code that falls out of the range of 2xx and is also not 304.
      // We will try to parse is as the legal the error message from the server first
      // For disabled validation we still parse error body in deserialization worker
      final response = e.response;
      if (response != null) {
        try {
          final data = unwrapBridgedResponseData(response.data);
          return _errorFromErrorDto(ErrorDto.fromJson(data as Map<String, dynamic>));
        } catch (_) {
          return MyError.from(e);
        }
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

    switch (e) {
      // HTTP error body: the worker recognized ErrorDto before (or instead of) the success DTO.
      // Optional-key success DTOs would otherwise parse `{code, message}` as empty data.
      case ErrorDto():
        return _errorFromErrorDto(e);
      // Success DTO missing required keys. API ErrorDto bodies are thrown as [ErrorDto] above.
      case MissingRequiredKeysException():
        return MyError.from(e);
      default:
        // Something happened in setting up or sending the request that triggered an Error
        // Should never happen because Dio throws only DioException objects but just in case
        assert(false, "Unexpected error from Dio: $e");
        return MyError.from(e);
    }
  }

  MyError _errorFromErrorDto(ErrorDto dto) {
    final ErrorDto(:code, :message) = dto;
    return switch (code) {
      'TOKEN_EXPIRED' => MyError(message, type: MyErrorType.tokenExpired),
      'INVALID_CREDENTIALS' => MyError.invalidCredentials(message),
      'NOT_AUTHENTICATED' || 'INVALID_TOKEN' => MyError.unauthorized(message),
      _ => MyError(message),
    };
  }
}
