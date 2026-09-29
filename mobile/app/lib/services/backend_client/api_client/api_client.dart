import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';

import 'dtos/dtos.dart';

export 'dtos/dtos.dart';

typedef ApiClientCredentials = ({
  String token,
  String refreshToken,
  String userId, // Not required for the API, but just as a demonstration of external data passed to the client
});

abstract class ApiClient {
  final _errorSubject = PublishSubject<MyError>();
  final _credentialsSubject = BehaviorSubject<ApiClientCredentials?>.seeded(null);

  FutureResult<void>? _refreshing;

  Stream<MyError> get errors => _errorSubject.stream;

  /// Latest session, including `null` after sign-out. Replays the current value to new listeners.
  Stream<ApiClientCredentials?> get credentials => _credentialsSubject.stream;

  ApiClientCredentials? get currentCredentials => _credentialsSubject.value;

  ApiClient();

  @visibleForTesting
  Future<void> dispose() async {
    await _errorSubject.close();
    await _credentialsSubject.close();
  }

  @protected
  @visibleForTesting
  void emitError(MyError error) => _errorSubject.add(error);

  void setCredentials(ApiClientCredentials? credentials) => _credentialsSubject.add(credentials);

  /// Refreshes the access token and publishes the new credentials.
  ///
  /// A refused refresh is emitted on [errors] as [MyErrorType.unauthorized], which ends the session.
  /// Offline, timeout, and other server failures leave the session in place.
  FutureResult<void> refreshSession() async {
    final result = await refreshToken();
    if (result.isError) {
      return Result.error(failedRefresh(result.requiredError));
    }
    return result;
  }

  FutureResult<SignInResponseDto> signIn(SignInRequestDto request);

  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request);

  FutureResult<CredentialsHintDto> getCredentialsHint();

  FutureResult<UsersDto> getUsers();

  FutureResult<UserDto> getMyUser();

  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId});

  FutureResult<CommentsDto> getPostComments({required PostIdDto postId});

  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId});

  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId});

  /// Transport-specific refresh call. Does not update [credentials]; [refreshToken] does that.
  @protected
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken);

  /// Offline, timeout, or a non-auth server failure keeps the session. A refused refresh is
  /// unauthorized so the Auth feature clears it and shows the sign-in page.
  @protected
  MyError failedRefresh(MyError refreshError) {
    if (refreshError.type case MyErrorType.offline || MyErrorType.network || MyErrorType.other) {
      return refreshError;
    }
    final error = MyError.unauthorized(refreshError.message);
    emitError(error);
    return error;
  }

  /// Coalesced access-token refresh. Used by REST retry and GraphQL's expiry link.
  @protected
  FutureResult<void> refreshToken() {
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

  /// Shared fallback. Transports override for Dio / GraphQL / etc.
  @protected
  // ignore: avoid-dynamic
  MyError parseError(dynamic e) {
    if (e is MyError) {
      return e;
    }
    assert(false, 'Unexpected API error: $e');
    return MyError.from(e);
  }

  FutureResult<void> _refreshTokenOnce() async {
    final credentials = _credentialsSubject.value;
    final token = credentials?.refreshToken ?? '';
    if (credentials == null || token.isEmpty) {
      return Result.error(MyError.unauthorized('Not authenticated'));
    }

    final result = await refreshCredentials(token);
    if (result.isError) {
      return Result.error(result.requiredError);
    }

    final dto = result.requiredValue;
    setCredentials((token: dto.token, refreshToken: dto.refreshToken, userId: dto.userId));
    return Result.value(null);
  }
}
