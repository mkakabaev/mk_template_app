import 'dart:async';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import 'package:core/core.dart';

import '../../../networking/error_mappers.dart';
import '../../client_device_tag.dart';
import '../api_client.dart';

import 'retrofit/retrofit_auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

const _delayZoneKey = #apiClientDelayMilliseconds;

class RestApiClient extends ApiClient {
  late final RestRetrofitClient _client;
  final ClientDeviceTag? _deviceTag;
  final _dio = Dio();

  RestApiClient({required String endpoint, required super.session, ClientDeviceTag? deviceTag})
    : _deviceTag = deviceTag {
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
              handler.reject(DioException(requestOptions: options, error: AppError.unauthorized('Not authenticated')));
              return;
            }
            options.headers['Authorization'] = 'Bearer ${credentials.token}';
          }

          _deviceTag?.applyTag(options.headers);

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

  Object? _parseDioException(DioException e) {
    final DioException(:response, error: underlyingError, message: dioErrorMessage, type: dioErrorType) = e;

    if (underlyingError is AppError) {
      return underlyingError;
    }

    var message = dioErrorMessage;

    if (response != null) {
      // Fetching ErrorDto
      try {
        final data = unwrapBridgedResponseData(response.data);
        final dto = ErrorDto.fromJson(data as Map<String, dynamic>);
        return fromApiCode(dto.code, dto.message);
      } catch (_) {}

      // Hide verbose Dio message
      if (message?.startsWith('This exception was thrown because') ?? false) {
        message = response.statusMessage;
      }

      // From HTTP status
      final error = fromHttpResponse(statusCode: response.statusCode, message: message);
      if (error != null) {
        return error;
      }
    }

    // Default error handling
    switch (dioErrorType) {
      case .connectionError:
      case .connectionTimeout:
      case .sendTimeout:
      case .receiveTimeout:
      case .badCertificate:
        return AppError(message ?? 'Network error', type: .network);
      default:
        if (underlyingError != null) {
          return AppError.from(underlyingError);
        }
        return null;
    }
  }

  AppError _parseError(Object e) {
    // First we try to parse (or unpack) the error as a DioException
    if (e is DioException) {
      e = _parseDioException(e) ?? e;
    }

    switch (e) {
      case AppError():
        return e;
      case ErrorDto(:final code, :final message):
        return fromApiCode(code, message);
      case MissingRequiredKeysException(:final message):
      case FormatException(:final message):
        return AppError(message);
      default:
        assert(false, 'Unexpected API error: $e');
        return AppError.from(e);
    }
  }

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append `?delay=` so the backend sleeps before responding.
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor. An expired access
  /// token is refreshed via [BackendSession.refreshSession] and the call is repeated once.
  FutureResult<T> _send<T>(Future<T> Function(RestRetrofitClient client) requestBody, {int? delayMilliseconds}) async {
    var result = await _attempt(requestBody, delayMilliseconds: delayMilliseconds);

    if (result.isError && result.requiredError.isType(.tokenExpired)) {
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
      return Result<T>.error(_parseError(e), st);
    }
  }
}
