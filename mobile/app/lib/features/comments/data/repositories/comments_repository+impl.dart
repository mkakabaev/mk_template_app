import 'dart:async';

import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/realtime/realtime_client.dart';
import 'package:app/services/local_store/local_store.dart';
import 'package:core/core.dart';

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
  final _sessions = <PostId, _CommentsSession>{};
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
          if (_activeUserId != null && userId == null) {
            unawaited(_clearSessions());
          }
          _activeUserId = userId;
        });
    _disposeBag.subscriptions <<
        _realtimeClient.likeChanges.where((event) => event.targetType == .comment).listen((event) {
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
  ValueStream<ValueState<Comments>> commentsForPost(PostId postId) => _session(postId).valueStream;

  @override
  Future<ValueState<Comments>> reloadCommentsForPost(PostId postId) => _session(postId).reload();

  @override
  FutureResult<void> toggleLike(CommentId commentId) async {
    final result = await _apiClient.toggleCommentLike(commentId: CommentIdDto(commentId.toWire));
    if (result.isError) {
      return Result.error(result.requiredError);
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

  _CommentsSession _session(PostId postId) =>
      _sessions.putIfAbsent(postId, () => _CommentsSession(postId, _apiClient, _localStore));

  Future<void> _clearSessions() async {
    final sessions = _sessions.values.toList();
    _sessions.clear();
    for (final session in sessions) {
      await session.dispose();
    }
  }
}

class _CommentsSession {
  final PostId postId;
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final _subject = BehaviorSubject<ValueState<Comments>>.seeded(const ValueState.empty());
  StreamSubscription<List<LocalCommentDto>>? _watchSub;
  Comments? _cached;
  var _isSyncing = false;
  AppError? _syncError;
  Completer<ValueState<Comments>>? _reloadCompleter;

  ValueStream<ValueState<Comments>> get valueStream => _subject.stream;

  _CommentsSession(this.postId, this._apiClient, this._localStore) {
    _watchSub = _localStore.watchCommentsForPost(postId.toWire).listen((rows) {
      // Ignore the initial empty emission until we have a snapshot (or a non-empty cache).
      if (rows.isEmpty && _cached == null) {
        return;
      }
      _cached = Comments(items: rows.map((e) => e.toComment()).sortedById());
      _emit();
    });
  }

  Future<void> dispose() async {
    await _watchSub?.cancel();
    _watchSub = null;
    await _subject.close();
  }

  Future<ValueState<Comments>> reload() async {
    final existing = _reloadCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = _reloadCompleter = Completer<ValueState<Comments>>();
    _isSyncing = true;
    _syncError = null;
    _emit();

    try {
      final result = await _apiClient.getPostComments(postId: PostIdDto(postId.toWire));
      if (result.isError) {
        _syncError = result.requiredError;
      } else {
        final local = result.requiredValue.comments.map((e) => e.toLocalCommentDto()).toList();
        await _localStore.replaceCommentsForPost(postId.toWire, local);
        // Watch may lag; apply network result immediately for callers awaiting reload.
        _cached = Comments(items: local.map((e) => e.toComment()).sortedById());
      }
    } catch (e) {
      _syncError = AppError.from(e);
    } finally {
      _isSyncing = false;
      _emit();
      completer.complete(_subject.value);
      _reloadCompleter = null;
    }

    return completer.future;
  }

  void _emit() {
    if (_subject.isClosed) {
      return;
    }

    final comments = _cached;
    if (_isSyncing) {
      _subject.value = ValueState.loading(comments);
      return;
    }

    final syncError = _syncError;
    if (syncError != null) {
      _subject.value = ValueState.loadFailed(syncError, comments);
      return;
    }

    if (comments != null) {
      _subject.value = ValueState.loaded(comments);
      return;
    }
    assert(false, 'Should be unreachable - comments should always be available by the time we emit');
  }
}

extension on CommentDto {
  LocalCommentDto toLocalCommentDto() => LocalCommentDto(
    id: id.value,
    postId: postId.value,
    userId: userId.value,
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
