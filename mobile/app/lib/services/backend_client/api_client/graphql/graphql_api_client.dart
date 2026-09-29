import 'package:core/core.dart';

import '../api_client.dart';

import 'graphql_api.dart';

class GraphqlApiClient extends ApiClient {
  late final GraphqlApi _graphql;

  GraphqlApiClient({required String endpoint, required super.session}) {
    _graphql = GraphqlApi(
      endpoint: endpoint,
      readAccessToken: () => session.credentials.value?.token,
      refreshSession: _refreshAfterExpiry,
    );
  }

  @override
  FutureResult<SignInResponseDto> signIn(SignInRequestDto request) => _send(() => _graphql.login(request));

  @override
  FutureResult<SignInResponseDto> signUp(SignUpRequestDto request) => _send(() => _graphql.register(request));

  @override
  FutureResult<CredentialsHintDto> getCredentialsHint() =>
      _send(() => _graphql.credentialsHint(delayMilliseconds: 1000));

  @override
  FutureResult<UsersDto> getUsers() => _send(() => _graphql.users());

  @override
  FutureResult<UserDto> getMyUser() => _send(() => _graphql.me(delayMilliseconds: 1000));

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
  FutureResult<SignInResponseDto> refreshCredentials(String refreshToken) async {
    try {
      return Result.value(await _graphql.refresh(refreshToken: refreshToken));
    } on GraphqlSessionError catch (error, stackTrace) {
      return Result.error(error.error, stackTrace);
    } catch (error, stackTrace) {
      return Result.error(parseError(error), stackTrace);
    }
  }

  FutureResult<T> _send<T>(Future<T> Function() body) async {
    try {
      return Result.value(await body());
    } on GraphqlSessionError catch (error, stackTrace) {
      return Result.error(error.error, stackTrace);
    } catch (error, stackTrace) {
      return Result.error(parseError(error), stackTrace);
    }
  }

  Future<MyError?> _refreshAfterExpiry() async {
    final result = await session.refreshSession();
    if (result.isError) {
      return result.requiredError;
    }
    return null;
  }
}
