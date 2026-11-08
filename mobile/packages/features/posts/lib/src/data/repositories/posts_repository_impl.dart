import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:backend_client/backend_client.dart';
import 'package:core/core.dart';
import 'package:local_store/local_store.dart';
import 'package:users/users.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/post_id.dart';
import '../../domain/entities/posts.dart';
import '../../domain/repositories/posts_repository.dart';

@LazySingleton(as: PostsRepository)
class PostsRepositoryImpl with Loggable implements PostsRepository {
  final _disposeBag = DisposeBag();
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final RealtimeClient _realtimeClient;

  final _postsByUser = <UserId, _PostsForUser>{};
  UserId? _myUserId;

  @override
  Tags get logTags => const Tags('PostsRepositoryImpl');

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

          final previous = _myUserId;
          _myUserId = userId;
          if (previous != null && userId == null) {
            _clearPostsByUser();
          }
        });
    _disposeBag.subscriptions <<
        _realtimeClient.likeChanges.where((event) => event.targetType == .post).listen((event) {
          if (_myUserId == null) {
            return;
          }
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
  ValueStream<ValueState<Posts>> postsForUser(UserId userId) => _forUser(userId).valueStream;

  @override
  Future<ValueState<Posts>> reloadPostsForUser(UserId userId) => _forUser(userId).reload();

  @override
  FutureResult<void> toggleLike(PostId postId) async {
    final result = await _apiClient.togglePostLike(postId: PostIdDto(postId.toWire));
    if (result.isError) {
      return Result.error(result.requiredError);
    }
    if (_myUserId == null) {
      return Result.error(AppError.unauthenticated());
    }
    final state = result.requiredValue;
    await _localStore.patchPostLikes(postId: postId.toWire, likesCount: state.likesCount, likedByMe: state.likedByMe);
    return Result.value(null);
  }

  @override
  void subscribeToLikes(UserId userId) => _realtimeClient.subscribeUserPosts(userId.toWire);

  @override
  void unsubscribeFromLikes(UserId userId) => _realtimeClient.unsubscribeUserPosts(userId.toWire);

  _PostsForUser _forUser(UserId userId) =>
      _postsByUser.putIfAbsent(userId, () => _PostsForUser(userId, _apiClient, _localStore));

  void _clearPostsByUser() {
    for (final entry in _postsByUser.values) {
      entry.dispose();
    }
    _postsByUser.clear();
  }
}

class _PostsForUser {
  final UserId userId;
  final ApiClient _apiClient;
  final LocalStore _localStore;
  late final ValueStateHost<Posts> _host;

  ValueStream<ValueState<Posts>> get valueStream => _host.valueStream;

  _PostsForUser(this.userId, this._apiClient, this._localStore) {
    _host = ValueStateHost(
      fetch: _fetch,
      writeCache: _writeCache,
      // No readCache: observeLocal is the local source of truth.
      observeLocal: _localStore.watchPostsForUser(userId.toWire).map(_mapRows),
      acceptLocal: (value, current) => current.hasValue || value.items.isNotEmpty,
    );
  }

  Future<ValueState<Posts>> reload() => _host.reload();

  void dispose() {
    _host.dispose();
  }

  FutureResult<Posts> _fetch() async {
    return (await _apiClient.getPostsForUser(
      userId: UserIdDto(userId.toWire),
    )).map((dto) => Posts(items: dto.posts.map((post) => post.toPost()).sortedById()));
  }

  Future<void> _writeCache(Posts posts) {
    return _localStore.replacePostsForUser(userId.toWire, posts.items.map((post) => post.toLocalPostDto()).toList());
  }

  static Posts _mapRows(List<LocalPostDto> rows) => Posts(items: rows.map((post) => post.toPost()).sortedById());
}

extension on PostDto {
  Post toPost() => Post(
    id: PostId.fromWire(id.value),
    userId: UserId.fromWire(userId.value),
    title: title,
    body: body,
    tags: tags,
    commentsCount: commentsCount,
    likesCount: likesCount,
    likedByMe: likedByMe,
    createdAt: createdAt,
  );
}

extension on Post {
  LocalPostDto toLocalPostDto() => LocalPostDto(
    id: id.toWire,
    userId: userId.toWire,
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
