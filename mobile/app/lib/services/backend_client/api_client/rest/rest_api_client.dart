import 'dart:async';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import 'package:core/core.dart';

import '../api_client.dart';
import '../error_mapper.dart';

import 'retrofit/retrofit_auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

const _delayZoneKey = #apiClientDelayMilliseconds;

class RestApiClient extends ApiClient {
  late final RestRetrofitClient _client;
  final _dio = Dio();

  RestApiClient({required String endpoint, required super.session}) {
    _dio.options.baseUrl = endpoint;
    _dio.transformer = RetrofitWorkerBridgeTransformer();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final delay = Zone.current[_delayZoneKey];
          if (delay is int && delay > 0) {
            options.queryParameters['delay'] = delay;
          }

          if (options.authMode == AuthMode.bearer) {
            final credentials = session.credentials.value;
            if (credentials == null) {
              handler.reject(DioException(requestOptions: options, error: MyError.unauthorized('Not authenticated')));
              return;
            }
            options.headers['Authorization'] = 'Bearer ${credentials.token}';
          }

          handler.next(options);
        },
      ),
    );
    _client = RestRetrofitClient(_dio);
  }

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) => _send((client) => client.signIn(request));

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) => _send((client) => client.register(request));

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() =>
      _send((client) => client.getCredentialsHint(), delayMilliseconds: 1000);

  @override
  FutureResult<UsersDto> getUsers() => _send((client) => client.getUsers());

  @override
  FutureResult<UserDto> getMyUser() => _send((client) => client.getMyUser(), delayMilliseconds: 1000);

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
  MyError parseError(Object e) {
    if (e is DioException) {
      final rejection = e.error;
      if (rejection is MyError) {
        return rejection;
      }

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
      ErrorDto(:final code, :final message) => errorFromApiCode(code, message),
      MissingRequiredKeysException() => MyError.from(e),
      _ => super.parseError(e),
    };
  }

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append `?delay=` so the backend sleeps before responding.
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor. An expired access
  /// token is refreshed via [BackendSession.refreshSession] and the call is repeated once.
  FutureResult<T> _send<T>(Future<T> Function(RestRetrofitClient client) requestBody, {int? delayMilliseconds}) async {
    var result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);

    if (result.isError && result.requiredError.type == MyErrorType.tokenExpired) {
      final tokenRefreshingResult = await session.refreshSession();
      if (tokenRefreshingResult.isError) {
        return Result<T>.error(tokenRefreshingResult.requiredError);
      }

      result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);
    }

    return result;
  }

  FutureResult<T> _attempt<T>(
    Future<T> Function(RestRetrofitClient client) requestBody, {
    int? delayMilliseconds,
  }) async {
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
