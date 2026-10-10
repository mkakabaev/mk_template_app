import 'dart:async';

import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/realtime/realtime_client.dart';
import 'package:app/services/local_store/local_store.dart';
import 'package:core/core.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/post_id.dart';
import '../../domain/entities/posts.dart';
import '../../domain/repositories/posts_repository.dart';

@LazySingleton(as: PostsRepository)
class PostsRepositoryImpl with LoggerObject implements PostsRepository {
  final _disposeBag = DisposeBag();
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final RealtimeClient _realtimeClient;

  final _userPostsSessions = <UserId, _UserPostsSession>{};
  UserId? _myUserId;

  @override
  String get logName => 'PostsRepositoryImpl';

  PostsRepositoryImpl(
    this._apiClient,
    this._localStore,
    this._realtimeClient,
    ObserveMyUserUseCase observeMyUserUseCase,
  ) {
    _disposeBag.subscriptions <<
        observeMyUserUseCase().map((s) => s.value?.id).listen((userId) {
          if (_myUserId == userId) {
            return;
          }

          final myUserId = _myUserId;
          if (myUserId != null && userId == null) {
            final previous = myUserId;
            unawaited(_tearDownSession(clearUserId: previous));
          }
          
          _myUserId = userId;
        });
    _disposeBag.subscriptions <<
        _realtimeClient.likeChanges.where((event) => event.targetType == .post).listen((event) {
          unawaited(
            _localStore.patchPostLikes(
              postId: event.targetId,
              likesCount: event.likesCount,
              likedByMe: event.likedByMe,
            ),
          );
        });
  }

  @override
  ValueStream<ValueState<Posts>> postsForUser(UserId userId) => _userPostsSession(userId).stream;

  @override
  Future<ValueState<Posts>> reloadPostsForUser(UserId userId) => _userPostsSession(userId).reload();

  @override
  FutureResult<void> toggleLike(PostId postId) async {
    final result = await _apiClient.togglePostLike(postId: PostIdDto(postId.toWire));
    if (result.isError) {
      return Result.error(result.requiredError);
    }
    final state = result.requiredValue;
    await _localStore.patchPostLikes(postId: postId.toWire, likesCount: state.likesCount, likedByMe: state.likedByMe);
    return Result.value(null);
  }

  @override
  void subscribeToLikes(UserId userId) => _realtimeClient.subscribeUserPosts(userId.toWire);

  @override
  void unsubscribeFromLikes(UserId userId) => _realtimeClient.unsubscribeUserPosts(userId.toWire);

  Future<void> _tearDownSession({required UserId clearUserId}) async {
    await _clearUserPostsSessions();
    await _localStore.clearUserData(clearUserId.toWire);
  }

  _UserPostsSession _userPostsSession(UserId userId) =>
      _userPostsSessions.putIfAbsent(userId, () => _UserPostsSession(userId, _apiClient, _localStore));

  Future<void> _clearUserPostsSessions() async {
    final sessions = _userPostsSessions.values.toList();
    _userPostsSessions.clear();
    for (final session in sessions) {
      await session.dispose();
    }
  }
}

class _UserPostsSession {
  final UserId userId;
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final _subject = BehaviorSubject<ValueState<Posts>>.seeded(const ValueState.empty());
  StreamSubscription<List<LocalPostDto>>? _watchSub;
  Posts? _cachedPosts;
  var _isSyncing = false;
  MyError? _syncError;
  Completer<ValueState<Posts>>? _reloadCompleter;

  ValueStream<ValueState<Posts>> get stream => _subject.stream;

  _UserPostsSession(this.userId, this._apiClient, this._localStore) {
    _watchSub = _localStore.watchPostsForUser(userId.toWire).listen((rows) {
      if (rows.isEmpty && _cachedPosts == null) {
        return;
      }
      _cachedPosts = Posts(items: rows.map((post) => post.toPost()).sortedById());
      _emit();
    });
  }

  Future<void> dispose() async {
    await _watchSub?.cancel();
    _watchSub = null;
    await _subject.close();
  }

  Future<ValueState<Posts>> reload() async {
    final existing = _reloadCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = _reloadCompleter = Completer<ValueState<Posts>>();
    _isSyncing = true;
    _syncError = null;
    _emit();

    try {
      final posts = await _apiClient.getPostsForUser(userId: UserIdDto(userId.toWire));
      if (posts.isError) {
        _syncError = posts.requiredError;
      } else {
        final local = posts.requiredValue.posts.map((post) => post.toLocalPostDto()).toList();
        await _localStore.replacePostsForUser(userId.toWire, local);
        _cachedPosts = Posts(items: local.map((post) => post.toPost()).sortedById());
      }
    } catch (e) {
      _syncError = MyError.from(e);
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
    final posts = _cachedPosts;
    if (_isSyncing) {
      _subject.value = ValueState.loading(posts);
      return;
    }

    final syncError = _syncError;
    if (syncError != null) {
      _subject.value = ValueState.loadFailed(syncError, posts);
      return;
    }

    if (posts != null) {
      _subject.value = ValueState.loaded(posts);
      return;
    }
    _subject.value = const ValueState.empty();
  }
}

extension on PostDto {
  LocalPostDto toLocalPostDto() => LocalPostDto(
    id: id.value,
    userId: userId.value,
    title: title,
    body: body,
    tags: tags,
    commentsCount: commentsCount,
    likesCount: likesCount,
    likedByMe: likedByMe,
    updatedAt: createdAt,
  );
}

extension on LocalPostDto {
  Post toPost() => Post(
    id: PostId.fromWire(id),
    title: title,
    body: body,
    userId: UserId.fromWire(userId),
    tags: tags,
    commentsCount: commentsCount,
    likesCount: likesCount,
    likedByMe: likedByMe,
    createdAt: updatedAt,
  );
}

extension on Iterable<Post> {
  List<Post> sortedById() => [...this]..sort((a, b) => a.id.compareTo(b.id));
}
