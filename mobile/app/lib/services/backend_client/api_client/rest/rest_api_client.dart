import 'dart:async';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import 'package:core/core.dart';

import '../api_client.dart';
import '../error_mapper.dart';

import 'retrofit/auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

const _delayZoneKey = #apiClientDelayMilliseconds;

/// REST transport for [ApiClient] (Dio + Retrofit).
class RestApiClient extends ApiClient {
  late final RestClient _client;
  final _dio = Dio();

  RestApiClient({required String endpoint}) {
    _dio.options.baseUrl = endpoint;
    // TEMP: do not treat 4xx/5xx as DioException.badResponse.
    // _dio.options.validateStatus = (_) => true;
    _dio.transformer = RetrofitWorkerBridgeTransformer();
    // dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    // _dio.interceptors.add(PrettyDioLogger());
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final delay = Zone.current[_delayZoneKey];
          if (delay is int && delay > 0) {
            options.queryParameters['delay'] = delay;
          }

          if (options.authMode == AuthMode.bearer) {
            final credentials = currentCredentials;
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

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) => _send((client) => client.signIn(request));

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) => _send((client) => client.register(request));

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() {
    const delayMilliseconds = 1000;
    return _send((client) => client.getCredentialsHint(), delayMilliseconds: delayMilliseconds);
  }

  @override
  FutureResult<UsersDto> getUsers() => _send((client) => client.getUsers());

  @override
  FutureResult<UserDto> getMyUser() {
    const delayMilliseconds = 1000;
    return _send((client) => client.getMyUser(), delayMilliseconds: delayMilliseconds);
  }

  @override
  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) =>
      _send((client) => client.getPostsForUser(userId: userId.value));

  @override
  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) =>
      _send((client) => client.getPostComments(postId: postId.value));

  @override
  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId}) =>
      _send((client) => client.togglePostLike(postId: postId.value));

  @override
  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId}) =>
      _send((client) => client.toggleCommentLike(commentId: commentId.value));

  @override
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken) =>
      _attempt((client) => client.refresh(RefreshTokenRequestDto(refreshToken: refreshToken)));

  @override
  // ignore: avoid-dynamic
  MyError parseError(dynamic e) {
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
          final dto = ErrorDto.fromJson(data as Map<String, dynamic>);
          return errorFromApiCode(dto.code, dto.message);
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

    return switch (e) {
      // HTTP error body: the worker recognized ErrorDto before (or instead of) the success DTO.
      // Optional-key success DTOs would otherwise parse `{code, message}` as empty data.
      ErrorDto(:final code, :final message) => errorFromApiCode(code, message),
      // Success DTO missing required keys. API ErrorDto bodies are thrown as [ErrorDto] above.
      MissingRequiredKeysException() => MyError.from(e),
      _ => super.parseError(e),
    };
  }

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append `?delay=` so the backend sleeps before responding.
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor. An expired access
  /// token is refreshed via public `POST /auth/refresh` and the call is repeated once. A refused
  /// refresh ends the session; [MyErrorType.offline], [MyErrorType.network], or a non-auth server
  /// failure fails only this request and keeps the session.
  FutureResult<T> _send<T>(Future<T> Function(RestClient client) requestBody, {int? delayMilliseconds}) async {
    var result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);

    if (result.isError && result.requiredError.type == MyErrorType.tokenExpired) {
      final tokenRefreshingResult = await refreshToken();
      if (tokenRefreshingResult.isError) {
        return Result<T>.error(failedRefresh(tokenRefreshingResult.requiredError));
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
        future = runZoned(() => requestBody(_client), zoneValues: {_delayZoneKey: delayMilliseconds});
      } else {
        future = requestBody(_client);
      }
      return Result.value(await future);
    } catch (e, st) {
      return Result<T>.error(parseError(e), st);
    }
  }
}
