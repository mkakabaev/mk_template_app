import 'package:core/core.dart';

import '../api_client.dart';
import 'graphql_api.dart';

class GraphqlApiClient extends ApiClient {
  late final GraphqlApi _graphql;

  GraphqlApiClient({ required String endpoint }) {
    _graphql = GraphqlApi(
      endpoint: endpoint,
      readAccessToken: () => currentCredentials?.token,
      refreshSession: _refreshAfterExpiry,
    );
  }

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) => _send(() => _graphql.login(request));

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) => _send(() => _graphql.register(request));

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() {
    const delayMilliseconds = 1000;
    return _send(() => _graphql.credentialsHint(delayMilliseconds: delayMilliseconds));
  }

  @override
  FutureResult<UsersDto> getUsers() => _send(() => _graphql.users());

  @override
  FutureResult<UserDto> getMyUser() {
    const delayMilliseconds = 1000;
    return _send(() => _graphql.me(delayMilliseconds: delayMilliseconds));
  }

  @override
  FutureResult<PostsDto> getPostsForUser({required UserIdDto userId}) =>
      _send(() => _graphql.postsForUser(userId: userId.value));

  @override
  FutureResult<CommentsDto> getPostComments({required PostIdDto postId}) =>
      _send(() => _graphql.postComments(postId: postId.value));

  @override
  FutureResult<LikeStateDto> togglePostLike({required PostIdDto postId}) =>
      _send(() => _graphql.togglePostLike(postId: postId.value));

  @override
  FutureResult<LikeStateDto> toggleCommentLike({required CommentIdDto commentId}) =>
      _send(() => _graphql.toggleCommentLike(commentId: commentId.value));

  @override
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken) =>
      _attempt(() => _graphql.refresh(refreshToken: refreshToken));

  FutureResult<T> _send<T>(Future<T> Function() body) async {
    try {
      return Result.value(await body());
    } on GraphqlSessionError catch (error, stackTrace) {
      return Result.error(error.error, stackTrace);
    } catch (error, stackTrace) {
      final parsed = parseError(error);
      emitError(parsed);
      return Result.error(parsed, stackTrace);
    }
  }

  Future<MyError?> _refreshAfterExpiry() async {
    final result = await refreshToken();
    if (result.isError) {
      return failedRefresh(result.requiredError);
    }
    return null;
  }

  FutureResult<T> _attempt<T>(Future<T> Function() body) async {
    try {
      return Result.value(await body());
    } catch (error, stackTrace) {
      return Result.error(parseError(error), stackTrace);
    }
  }
}
