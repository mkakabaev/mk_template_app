import 'dart:async';

import 'package:core/core.dart';

import 'package:app/app_config.dart';
import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

/// In-memory [ApiClient]. Repositories see the same methods; nothing hits Dio.
class FakeApiClient extends ApiClient {
  FakeApiClient()
    : super(
        const AppConfig(
          flavor: Flavor.dev,
          title: 'test',
          apiBaseUrl: 'http://test.invalid',
          localStoreEngine: LocalStoreEngine.drift,
        ),
      );

  final signInRequests = <SignInRequestDto>[];
  Result<SignInResponseDto> signInResult = Result.error(MyError('signIn not stubbed'));

  final signUpRequests = <SignUpRequestDto>[];
  Result<SignInResponseDto> signUpResult = Result.error(MyError('signUp not stubbed'));

  var credentialsHintCalls = 0;
  Result<CredentialsHintDto> credentialsHintResult = Result.error(MyError('hint not stubbed'));

  var getMyUserCalls = 0;
  Result<UserDto> getMyUserResult = Result.error(MyError('getMyUser not stubbed'));

  final postsRequests = <UserIdDto>[];
  Result<PostsDto> postsResult = Result.error(MyError('posts not stubbed'));

  final commentRequests = <PostIdDto>[];
  Result<CommentsDto> commentsResult = Result.error(MyError('comments not stubbed'));

  final setCredentialsCalls = <ApiClientCredentials?>[];

  final _errors = StreamController<MyError>.broadcast();
  final _refreshed = StreamController<ApiClientCredentials>.broadcast();

  @override
  Stream<MyError> get errors => _errors.stream;

  @override
  Stream<ApiClientCredentials> get refreshedCredentials => _refreshed.stream;

  void emitError(MyError error) => _errors.add(error);

  void emitRefreshed(ApiClientCredentials credentials) => _refreshed.add(credentials);

  Future<void> close() async {
    await _errors.close();
    await _refreshed.close();
  }

  @override
  void setCredentials(ApiClientCredentials? credentials) {
    setCredentialsCalls.add(credentials);
    super.setCredentials(credentials);
  }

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
}
