import 'dart:async';

import 'package:core/core.dart';

import '../src/api_client/api_client.dart';
import '../src/backend_session.dart';

import 'fake_backend_session.dart';

class FakeApiClient extends ApiClient {
  final signInRequests = <SignInRequestDto>[];
  Result<SignInResponseDto> signInResult = Result.error(AppError('signIn not stubbed'));

  final signUpRequests = <SignUpRequestDto>[];
  Result<SignInResponseDto> signUpResult = Result.error(AppError('signUp not stubbed'));

  var credentialsHintCalls = 0;
  Result<CredentialsHintDto> credentialsHintResult = Result.error(AppError('hint not stubbed'));

  var getUsersCalls = 0;
  Result<UsersDto> getUsersResult = Result.error(AppError('getUsers not stubbed'));

  var getMyUserCalls = 0;
  Result<UserDto> getMyUserResult = Result.error(AppError('getMyUser not stubbed'));
  Completer<Result<UserDto>>? getMyUserCompleter;

  final postsRequests = <UserIdDto>[];
  Result<PostsDto> postsResult = Result.error(AppError('posts not stubbed'));
  Completer<Result<PostsDto>>? postsCompleter;

  final commentRequests = <PostIdDto>[];
  Result<CommentsDto> commentsResult = Result.error(AppError('comments not stubbed'));
  Completer<Result<CommentsDto>>? commentsCompleter;

  final postLikeRequests = <PostIdDto>[];
  Result<LikeStateDto> postLikeResult = Result.error(AppError('post like not stubbed'));

  final commentLikeRequests = <CommentIdDto>[];
  Result<LikeStateDto> commentLikeResult = Result.error(AppError('comment like not stubbed'));

  final refreshTokens = <String>[];
  Result<SignInResponseDto> refreshResult = Result.error(AppError('refresh not stubbed'));

  FakeApiClient({BackendSession? session}) : super(session: session ?? FakeBackendSession());

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) {
    signInRequests.add(request);
    return Future.value(signInResult);
  }

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) {
    signUpRequests.add(request);
    return Future.value(signUpResult);
  }

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() {
    credentialsHintCalls += 1;
    return Future.value(credentialsHintResult);
  }

  @override
  FutureResult<UsersDto> getUsers() {
    getUsersCalls += 1;
    return Future.value(getUsersResult);
  }

  @override
  FutureResult<UserDto> getMyUser() {
    getMyUserCalls += 1;
    return getMyUserCompleter?.future ?? Future.value(getMyUserResult);
  }

  @override
  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) {
    postsRequests.add(userId);
    return postsCompleter?.future ?? Future.value(postsResult);
  }

  @override
  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) {
    commentRequests.add(postId);
    return commentsCompleter?.future ?? Future.value(commentsResult);
  }

  @override
  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId}) {
    postLikeRequests.add(postId);
    return Future.value(postLikeResult);
  }

  @override
  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId}) {
    commentLikeRequests.add(commentId);
    return Future.value(commentLikeResult);
  }

  @override
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken) {
    refreshTokens.add(refreshToken);
    return Future.value(refreshResult);
  }
}
