import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../client_device_tag.dart';
import '../../networking/error_mappers.dart';
import '../api_client.dart';

import 'retrofit/retrofit_auth_extras.dart';
import 'retrofit/retrofit_entries.dart';
import 'retrofit/retrofit_workers.dart';

const _delayZoneKey = #apiClientDelayMilliseconds;

class RestApiClient extends ApiClient with Loggable {
  @visibleForTesting
  static const defaultConnectTimeout = Duration(seconds: 15);
  @visibleForTesting
  static const defaultReceiveTimeout = Duration(seconds: 30);
  @visibleForTesting
  static const defaultSendTimeout = Duration(seconds: 15);

  late final RestRetrofitClient _client;
  final ClientDeviceTag? _deviceTag;
  final _dio = Dio();

  RestApiClient({required String endpoint, required super.session, ClientDeviceTag? deviceTag})
    : _deviceTag = deviceTag {
    _dio.options.baseUrl = endpoint;
    _dio.options.connectTimeout = defaultConnectTimeout;
    _dio.options.receiveTimeout = defaultReceiveTimeout;
    _dio.options.sendTimeout = defaultSendTimeout;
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
              handler.reject(
                DioException(
                  requestOptions: options,
                  error: AppError.internalAppError('API entry <$endpoint> requires authentication'),
                ),
              );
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
  final logTags = const Tags.fromList(['API', 'REST']);

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) => _send('signIn', (rest) => rest.signIn(request));

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) => _send('signUp', (rest) => rest.register(request));

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() =>
      _send('getCredentialsHint', (rest) => rest.getCredentialsHint(), delayMilliseconds: 1000);

  @override
  FutureResult<UsersDto> getUsers() => _send('getUsers', (rest) => rest.getUsers());

  @override
  FutureResult<UserDto> getMyUser() => _send('getMyUser', (rest) => rest.getMyUser(), delayMilliseconds: 1000);

  @override
  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) =>
      _send('getPostsForUser', (rest) => rest.getPostsForUser(userId: userId.value));

  @override
  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) =>
      _send('getPostComments', (rest) => rest.getPostComments(postId: postId.value));

  @override
  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId}) =>
      _send('togglePostLike', (rest) => rest.togglePostLike(postId: postId.value));

  @override
  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId}) =>
      _send('toggleCommentLike', (rest) => rest.toggleCommentLike(commentId: commentId.value));

  @override
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken) =>
      _attempt('refreshCredentials', (rest) => rest.refresh(.new(refreshToken: refreshToken)), null);

  AppError _parseError(Object e, StackTrace st) {
    // First we try to parse (or unpack) the error as a DioException
    if (e is DioException) {
      e = _parseDioException(e);
    }

    switch (e) {
      case ErrorDto(:final code, :final message):
        return fromApiCode(code, message);
      case MissingRequiredKeysException(:final message):
      case FormatException(:final message):
        return AppError(message, stackTrace: st);
      default:
        return AppError.from(e, stackTrace: st);
    }
  }

  Object _parseDioException(DioException e) {
    final DioException(:response, error: underlyingError, message: dioErrorMessage, type: dioErrorType, :stackTrace) =
        e;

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
      case .connectionTimeout:
      case .sendTimeout:
      case .receiveTimeout:
        return AppError('Network timed out', type: .networkTimedOut);
      case .badCertificate:
      case .connectionError:
        return AppError.network(message ?? 'Network error');
      default:
        if (underlyingError != null) {
          return AppError.from(underlyingError, stackTrace: stackTrace, stackMergeStrategy: .betterNew);
        }
    }

    return e;
  }

  /// Sends a Retrofit call. Pass [delayMilliseconds] to append `?delay=` so the backend sleeps before responding.
  ///
  /// Endpoints annotated with `@Auth()` get their header from the interceptor. An expired access
  /// token is refreshed via [BackendSession.refreshSession] and the call is repeated once.
  FutureResult<T> _send<T>(
    String tag,
    Future<T> Function(RestRetrofitClient client) requestBody, {
    int? delayMilliseconds,
  }) async {
    var result = await _attempt(tag, requestBody, delayMilliseconds);

    if (result.isError && result.requiredError.isType(.tokenExpired)) {
      final tokenRefreshingResult = await session.refreshSession();
      if (tokenRefreshingResult.isError) {
        return Result<T>.error(tokenRefreshingResult.requiredError);
      }

      result = await _attempt("$tag#afterTokenRefresh", requestBody, delayMilliseconds);
    }

    return result;
  }

  FutureResult<T> _attempt<T>(
    String tag,
    Future<T> Function(RestRetrofitClient client) requestBody,
    int? delayMilliseconds,
  ) async {
    try {
      log('Request <$tag>...');
      final Future<T> future;
      if (delayMilliseconds != null) {
        future = runZoned(() => requestBody(_client), zoneValues: {_delayZoneKey: delayMilliseconds});
      } else {
        future = requestBody(_client);
      }
      return Result.value(await future);
    } catch (e, st) {
      final error = _parseError(e, st);
      if (error.isType(.tokenExpired)) {
        log('Request <$tag>: token expired, refreshing...');
      } else {
        log('Request <$tag> failed', error: error, stackTrace: st);
      }
      return Result<T>.error(error, st);
    }
  }
}
