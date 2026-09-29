import 'package:core/core.dart';

import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/backend_session.dart';

import 'backend_session_fake.dart';

class FakeApiClient extends ApiClient {
  final signInRequests = <SignInRequestDto>[];
  Result<SignInResponseDto> signInResult = Result.error(MyError('signIn not stubbed'));

  final signUpRequests = <SignUpRequestDto>[];
  Result<SignInResponseDto> signUpResult = Result.error(MyError('signUp not stubbed'));

  var credentialsHintCalls = 0;
  Result<CredentialsHintDto> credentialsHintResult = Result.error(MyError('hint not stubbed'));

  var getUsersCalls = 0;
  Result<UsersDto> getUsersResult = Result.error(MyError('getUsers not stubbed'));

  var getMyUserCalls = 0;
  Result<UserDto> getMyUserResult = Result.error(MyError('getMyUser not stubbed'));

  final postsRequests = <UserIdDto>[];
  Result<PostsDto> postsResult = Result.error(MyError('posts not stubbed'));

  final commentRequests = <PostIdDto>[];
  Result<CommentsDto> commentsResult = Result.error(MyError('comments not stubbed'));

  final postLikeRequests = <PostIdDto>[];
  Result<LikeStateDto> postLikeResult = Result.error(MyError('post like not stubbed'));

  final commentLikeRequests = <CommentIdDto>[];
  Result<LikeStateDto> commentLikeResult = Result.error(MyError('comment like not stubbed'));

  final refreshTokens = <String>[];
  Result<SignInResponseDto> refreshResult = Result.error(MyError('refresh not stubbed'));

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
    return Future.value(getMyUserResult);
  }

  @override
  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) {
    postsRequests.add(userId);
    return Future.value(postsResult);
  }

  @override
  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) {
    commentRequests.add(postId);
    return Future.value(commentsResult);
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
