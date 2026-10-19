import 'dart:async';

import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

import 'package:core/core.dart';

import '../../../networking/error_mappers.dart';
import '../../client_device_tag.dart';
import '../dtos/dtos.dart';

import 'graphql_dtos/credentials_hint.graphql.dart';
import 'graphql_dtos/login.graphql.dart';
import 'graphql_dtos/post_comments.graphql.dart';
import 'graphql_dtos/refresh.graphql.dart';
import 'graphql_dtos/register.graphql.dart';
import 'graphql_dtos/toggle_comment_like.graphql.dart';
import 'graphql_dtos/toggle_post_like.graphql.dart';
import 'graphql_dtos/users.graphql.dart';

const _delayZoneKey = #graphqlDelayMilliseconds;

/// GraphQL transport. [AuthLink] sends the bearer token, [HttpLink] posts to [endpoint],
/// and [_TokenRefreshLink] refreshes once when `extensions.code` is `TOKEN_EXPIRED`.
class GraphqlApi {
  static const _fetchPolicy = FetchPolicy.noCache;

  final GraphQLClient _client;

  GraphqlApi({
    required String endpoint,
    required String? Function() readAccessToken,
    required Future<AppError?> Function() refreshSession,
    required ClientDeviceTag? deviceTag,
  }) : _client = GraphQLClient(
         cache: GraphQLCache(store: InMemoryStore()),
         link: Link.from([
           _TokenRefreshLink(refreshSession: refreshSession),
           AuthLink(
             getToken: () {
               final token = readAccessToken();
               if (token == null || token.isEmpty) {
                 return null;
               }
               return 'Bearer $token';
             },
           ),
           HttpLink(endpoint, httpClient: _DelayQueryClient(http.Client(), deviceTag)),
         ]),
       );

  Future<CredentialsHintDto> credentialsHint({int? delayMilliseconds}) => _run(delayMilliseconds, () async {
    final result = await _client.query$CredentialsHint(Options$Query$CredentialsHint(fetchPolicy: _fetchPolicy));
    final data = _unwrap(result).credentialsHint;
    return CredentialsHintDto(username: data.username, password: data.password);
  });

  Future<SignInResponseDto> login(SignInRequestDto request, {int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.mutate$Login(
          Options$Mutation$Login(
            fetchPolicy: _fetchPolicy,
            variables: Variables$Mutation$Login(username: request.username, password: request.password),
          ),
        );
        final data = _unwrap(result).login;
        return _session(
          id: data.id,
          username: data.username,
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
        );
      });

  Future<SignInResponseDto> register(SignUpRequestDto request, {int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.mutate$Register(
          Options$Mutation$Register(
            fetchPolicy: _fetchPolicy,
            variables: Variables$Mutation$Register(username: request.username, password: request.password),
          ),
        );
        final data = _unwrap(result).register;
        return _session(
          id: data.id,
          username: data.username,
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
        );
      });

  Future<SignInResponseDto> refresh({required String refreshToken, int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.mutate$Refresh(
          Options$Mutation$Refresh(
            fetchPolicy: _fetchPolicy,
            context: const Context().withEntry(const _SkipTokenRefresh()),
            variables: Variables$Mutation$Refresh(refreshToken: refreshToken),
          ),
        );
        final data = _unwrap(result).refresh;
        return _session(
          id: data.id,
          username: data.username,
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
        );
      });

  Future<UsersDto> users({int? delayMilliseconds}) => _run(delayMilliseconds, () async {
    final result = await _client.query$Users(Options$Query$Users(fetchPolicy: _fetchPolicy));
    final data = _unwrap(result).users;
    return UsersDto(
      users: data.users
          .map(
            (user) => UserDto(
              username: user.username,
              firstName: user.firstName,
              lastName: user.lastName,
              id: UserIdDto(user.id),
              imageUrl: user.image,
            ),
          )
          .toList(),
    );
  });

  /// Sample without codegen. Replaces the generated request and field mapping:
  ///
  /// ```dart
  /// final result = await _client.query$Me(Options$Query$Me(fetchPolicy: _fetchPolicy));
  /// final user = _unwrap(result).me;
  /// return UserDto(
  ///   username: user.username,
  ///   firstName: user.firstName,
  ///   lastName: user.lastName,
  ///   id: UserIdDto(user.id),
  ///   imageUrl: user.image,
  /// );
  /// ```
  Future<UserDto> me({int? delayMilliseconds}) => _run(delayMilliseconds, () async {
    final result = await _client.query(
      QueryOptions(
        document: gql(r'''
          query Me {
            me {
              id
              username
              firstName
              lastName
              image
            }
          }
        '''),
        fetchPolicy: _fetchPolicy,
      ),
    );
    final me = _raw(result)['me'];
    return UserDto.fromJson(Map<String, dynamic>.from(me as Map));
  });

  /// Sample without codegen. Replaces the generated request and field mapping:
  ///
  /// ```dart
  /// final result = await _client.query$UserPosts(
  ///   Options$Query$UserPosts(
  ///     fetchPolicy: _fetchPolicy,
  ///     variables: Variables$Query$UserPosts(userId: userId),
  ///   ),
  /// );
  /// final posts = _unwrap(result).userPosts.posts;
  /// return PostsDto(
  ///   posts: posts
  ///       .map(
  ///         (post) => PostDto(
  ///           id: PostIdDto(post.id),
  ///           title: post.title,
  ///           body: post.body,
  ///           userId: UserIdDto(post.userId),
  ///           tags: post.tags,
  ///           commentsCount: post.commentsCount,
  ///           likesCount: post.likesCount,
  ///           likedByMe: post.likedByMe,
  ///           createdAt: post.createdAt,
  ///         ),
  ///       )
  ///       .toList(),
  /// );
  /// ```
  Future<PostsDto> postsForUser({required String userId, int? delayMilliseconds}) => _run(delayMilliseconds, () async {
    final result = await _client.query(
      QueryOptions(
        document: gql(r'''
          query UserPosts($userId: String!) {
            userPosts(userId: $userId) {
              posts {
                id
                title
                body
                userId
                tags
                commentsCount
                likesCount
                likedByMe
                createdAt
              }
            }
          }
        '''),
        variables: {'userId': userId},
        fetchPolicy: _fetchPolicy,
      ),
    );
    final userPosts = _raw(result)['userPosts'];
    return await deserializePostsDto(Map<String, dynamic>.from(userPosts as Map));
  });

  Future<CommentsDto> postComments({required String postId, int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.query$PostComments(
          Options$Query$PostComments(
            fetchPolicy: _fetchPolicy,
            variables: Variables$Query$PostComments(postId: postId),
          ),
        );
        final comments = _unwrap(result).postComments.comments;
        return CommentsDto(
          comments: comments
              .map(
                (comment) => CommentDto(
                  id: CommentIdDto(comment.id),
                  body: comment.body,
                  postId: PostIdDto(comment.postId),
                  userId: UserIdDto(comment.userId),
                  username: comment.username,
                  likesCount: comment.likesCount,
                  likedByMe: comment.likedByMe,
                ),
              )
              .toList(),
        );
      });

  Future<LikeStateDto> togglePostLike({required String postId, int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.mutate$TogglePostLike(
          Options$Mutation$TogglePostLike(
            fetchPolicy: _fetchPolicy,
            variables: Variables$Mutation$TogglePostLike(postId: postId),
          ),
        );
        final state = _unwrap(result).togglePostLike;
        return LikeStateDto(likesCount: state.likesCount, likedByMe: state.likedByMe);
      });

  Future<LikeStateDto> toggleCommentLike({required String commentId, int? delayMilliseconds}) =>
      _run(delayMilliseconds, () async {
        final result = await _client.mutate$ToggleCommentLike(
          Options$Mutation$ToggleCommentLike(
            fetchPolicy: _fetchPolicy,
            variables: Variables$Mutation$ToggleCommentLike(commentId: commentId),
          ),
        );
        final state = _unwrap(result).toggleCommentLike;
        return LikeStateDto(likesCount: state.likesCount, likedByMe: state.likedByMe);
      });

  Future<T> _run<T>(int? delayMilliseconds, Future<T> Function() body) {
    if (delayMilliseconds == null || delayMilliseconds <= 0) {
      return body();
    }
    return runZoned(body, zoneValues: {_delayZoneKey: delayMilliseconds});
  }

  T _unwrap<T>(QueryResult<T> result) {
    _check(result);
    final data = result.parsedData;
    if (data == null) {
      throw AppError('Empty GraphQL response');
    }
    return data;
  }

  /// JSON `data` object from a query that has no generated parser.
  Map<String, dynamic> _raw(QueryResult<Object?> result) {
    _check(result);
    final data = result.data;
    if (data == null) {
      throw AppError('Empty GraphQL response');
    }
    return data;
  }

  void _check<T>(QueryResult<T> result) {
    final failure = result.context.entry<_RefreshFailureEntry>();
    if (failure != null) {
      throw failure.error;
    }

    final exception = result.exception;
    if (exception != null) {
      _throwOperation(exception);
    }
  }

  Never _throwOperation(OperationException exception) {
    final link = exception.linkException;
    if (link is NetworkException) {
      throw AppError.network(link.message ?? 'No connection');
    }
    if (link is ServerException) {
      final original = link.originalException;
      if (original is http.ClientException) {
        throw AppError.network(original.message);
      }
      throw AppError.network('$original');
    }
    if (link != null) {
      throw AppError.network('$link');
    }

    final errors = exception.graphqlErrors;
    if (errors.isEmpty) {
      throw AppError('$exception');
    }
    final error = errors.first;
    final extensions = error.extensions;
    final code = extensions?['code'];
    final rawMessage = extensions?['message'];
    final message = rawMessage is String ? rawMessage : error.message;
    if (code is String) {
      throw fromApiCode(code, message);
    }
    throw AppError(message);
  }

  SignInResponseDto _session({
    required String id,
    required String username,
    required String accessToken,
    required String refreshToken,
  }) => SignInResponseDto(username: username, token: accessToken, refreshToken: refreshToken, userId: id);
}

class _SkipTokenRefresh extends ContextEntry {
  const _SkipTokenRefresh();

  @override
  List<Object?> get fieldsForEquality => const [];
}

class _RefreshFailureEntry extends ContextEntry {
  final AppError error;

  const _RefreshFailureEntry(this.error);

  @override
  List<Object?> get fieldsForEquality => [error];
}

class _TokenRefreshLink extends Link {
  final Future<AppError?> Function() refreshSession;

  _TokenRefreshLink({required this.refreshSession});

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    final next = forward;
    if (next == null) {
      throw AppError('No next link');
    }

    if (request.context.entry<_SkipTokenRefresh>() != null) {
      yield* next(request);
      return;
    }

    await for (final response in next(request)) {
      if (_errorCode(response) != 'TOKEN_EXPIRED') {
        yield response;
        continue;
      }

      // Refresh is its own request. Keep the caller's `?delay=` off it.
      final failure = await runZoned(refreshSession, zoneValues: {_delayZoneKey: null});
      if (failure == null) {
        yield* next(request);
        return;
      }
      yield Response(
        errors: response.errors,
        data: response.data,
        response: response.response,
        context: response.context.withEntry(_RefreshFailureEntry(failure)),
      );
    }
  }
}

String? _errorCode(Response response) {
  final errors = response.errors;
  if (errors == null || errors.isEmpty) {
    return null;
  }
  final code = errors.first.extensions?['code'];
  if (code is String) {
    return code;
  }
  return null;
}

class _DelayQueryClient extends http.BaseClient {
  final http.Client _inner;
  final ClientDeviceTag? _deviceTag;

  _DelayQueryClient(this._inner, this._deviceTag);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // ignore: avoid-dynamic
    _deviceTag?.applyTag(request.headers.cast<String, dynamic>());

    final delay = Zone.current[_delayZoneKey];
    if (delay is! int || delay <= 0 || request is! http.Request) {
      return _inner.send(request);
    }
    final next =
        http.Request(
            request.method,
            request.url.replace(queryParameters: {...request.url.queryParameters, 'delay': '$delay'}),
          )
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes
          ..followRedirects = request.followRedirects
          ..maxRedirects = request.maxRedirects
          ..persistentConnection = request.persistentConnection;
    return _inner.send(next);
  }

  @override
  void close() => _inner.close();
}
