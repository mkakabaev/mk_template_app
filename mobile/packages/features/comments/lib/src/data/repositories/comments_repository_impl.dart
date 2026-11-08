import 'dart:async';

import 'package:backend_client/backend_client.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:local_store/local_store.dart';
import 'package:mk_kit/mk_kit.dart';
import 'package:posts/posts.dart';
import 'package:users/users.dart';

import '../../domain/entities/comment.dart';
import '../../domain/entities/comment_id.dart';
import '../../domain/entities/comments.dart';
import '../../domain/repositories/comments_repository.dart';

@LazySingleton(as: CommentsRepository)
class CommentsRepositoryImpl implements CommentsRepository {
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final RealtimeClient _realtimeClient;
  final _disposeBag = DisposeBag();
  final _commentsByPost = <PostId, _CommentsForPost>{};
  UserId? _activeUserId;

  CommentsRepositoryImpl(
    this._apiClient,
    this._localStore,
    this._realtimeClient,
    ObserveMyUserUseCase observeMyUserUseCase,
  ) {
    _disposeBag.subscriptions <<
        observeMyUserUseCase().map((s) => s.value?.id).listen((userId) {
          if (_activeUserId == userId) {
            return;
          }
          final previous = _activeUserId;
          _activeUserId = userId;
          if (previous != null && userId == null) {
            _clearCommentsByPost();
          }
        });
    _disposeBag.subscriptions <<
        _realtimeClient.likeChanges.where((event) => event.targetType == .comment).listen((event) {
          if (_activeUserId == null) {
            return;
          }
          unawaited(
            _localStore.patchCommentLikes(
              commentId: event.targetId,
              likesCount: event.likesCount,
              likedByMe: event.likedByMe,
            ),
          );
        });
  }

  @override
  ValueStream<ValueState<Comments>> commentsForPost(PostId postId) => _forPost(postId).valueStream;

  @override
  Future<ValueState<Comments>> reloadCommentsForPost(PostId postId) => _forPost(postId).reload();

  @override
  FutureResult<void> toggleLike(CommentId commentId) async {
    final result = await _apiClient.toggleCommentLike(commentId: CommentIdDto(commentId.toWire));
    if (result.isError) {
      return Result.error(result.requiredError);
    }
    if (_activeUserId == null) {
      return Result.error(AppError.unauthenticated());
    }
    final state = result.requiredValue;
    await _localStore.patchCommentLikes(
      commentId: commentId.toWire,
      likesCount: state.likesCount,
      likedByMe: state.likedByMe,
    );
    return Result.value(null);
  }

  @override
  void subscribeToLikes(PostId postId) => _realtimeClient.subscribePostComments(postId.toWire);

  @override
  void unsubscribeFromLikes(PostId postId) => _realtimeClient.unsubscribePostComments(postId.toWire);

  _CommentsForPost _forPost(PostId postId) =>
      _commentsByPost.putIfAbsent(postId, () => _CommentsForPost(postId, _apiClient, _localStore));

  void _clearCommentsByPost() {
    for (final entry in _commentsByPost.values) {
      entry.dispose();
    }
    _commentsByPost.clear();
  }
}

class _CommentsForPost {
  final PostId postId;
  final ApiClient _apiClient;
  final LocalStore _localStore;
  late final ValueStateHost<Comments> _host;

  ValueStream<ValueState<Comments>> get valueStream => _host.valueStream;

  _CommentsForPost(this.postId, this._apiClient, this._localStore) {
    _host = ValueStateHost(
      fetch: _fetch,
      writeCache: _writeCache,
      // No readCache: observeLocal is the local source of truth.
      observeLocal: _localStore.watchCommentsForPost(postId.toWire).map(_mapRows),
      acceptLocal: (value, current) => current.hasValue || value.items.isNotEmpty,
    );
  }

  void dispose() {
    _host.dispose();
  }

  Future<ValueState<Comments>> reload() => _host.reload();

  FutureResult<Comments> _fetch() async {
    return (await _apiClient.getPostComments(
      postId: PostIdDto(postId.toWire),
    )).map((dto) => Comments(items: dto.comments.map((e) => e.toComment()).sortedById()));
  }

  Future<void> _writeCache(Comments comments) {
    return _localStore.replaceCommentsForPost(postId.toWire, comments.items.map((e) => e.toLocalCommentDto()).toList());
  }

  static Comments _mapRows(List<LocalCommentDto> rows) => Comments(items: rows.map((e) => e.toComment()).sortedById());
}

extension on CommentDto {
  Comment toComment() => Comment(
    id: CommentId.fromWire(id.value),
    body: body,
    postId: PostId.fromWire(postId.value),
    userId: UserId.fromWire(userId.value),
    username: username,
    likesCount: likesCount,
    likedByMe: likedByMe,
  );
}

extension on Comment {
  LocalCommentDto toLocalCommentDto() => LocalCommentDto(
    id: id.toWire,
    postId: postId.toWire,
    userId: userId.toWire,
    body: body,
    username: username,
    likesCount: likesCount,
    likedByMe: likedByMe,
  );
}

extension on LocalCommentDto {
  Comment toComment() => Comment(
    id: CommentId.fromWire(id),
    body: body,
    postId: PostId.fromWire(postId),
    userId: UserId.fromWire(userId),
    username: username,
    likesCount: likesCount,
    likedByMe: likedByMe,
  );
}

extension on Iterable<Comment> {
  List<Comment> sortedById() => [...this]..sort((a, b) => a.id.compareTo(b.id));
}
