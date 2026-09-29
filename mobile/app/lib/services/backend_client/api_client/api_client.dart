import 'package:flutter/foundation.dart';

import 'package:core/core.dart';

import '../backend_session.dart';

import 'dtos/dtos.dart';

export 'dtos/dtos.dart';

/// HTTP request/response port (REST or GraphQL queries/mutations).
///
/// Attaches [refreshCredentials] onto [session] so transports share one refresh path.
abstract class ApiClient {
  final BackendSession session;

  ApiClient({required this.session}) {
    session.attachRefreshCredentials(refreshCredentials);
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

  @protected
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken);

  @protected
  @mustCallSuper
  MyError parseError(Object e) {
    if (e is MyError) {
      return e;
    }
    assert(false, 'Unexpected API error: $e');
    return MyError.from(e);
  }
}
