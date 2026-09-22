import 'dart:async';

import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/post_id.dart';
import '../../domain/entities/posts.dart';
import '../../domain/repositories/posts_repository.dart';

@LazySingleton(as: PostsRepository)
class PostsRepositoryImpl with LoggerObject implements PostsRepository {
  final _disposeBag = DisposeBag();
  final ApiClient _apiClient;
  final LocalStore _localStore;

  final _myPostsSubject = BehaviorSubject<ValueState<Posts>>.seeded(ValueState.empty());
  var _userIdCompleter = Completer<UserId>();
  UserId? myUserId;

  StreamSubscription<List<LocalPostDto>>? _watchSub;
  Posts? _cachedPosts;
  var _isSyncing = false;
  MyError? _syncError;
  Completer<ValueState<Posts>>? _reloadCompleter;

  @override
  String get logName => 'PostsRepositoryImpl';

  PostsRepositoryImpl(this._apiClient, this._localStore, ObserveMyUserUseCase observeMyUserUseCase) {
    // We actually need only valid user id as a signal that session is opened and we can load own posts.
    // So here we subscribe to the user session and wait for the user id to be available. <null> means no session.
    _disposeBag.subscriptions <<
        observeMyUserUseCase().map((s) => s.value?.id).listen((userId) {
          // multiple events can be fired, but we need only the difference
          if (myUserId == userId) {
            return;
          }
          if (userId == null) {
            // Some ID => null transformations, i.e. session was ended. Reset the data and start a new session
            if (_userIdCompleter.isCompleted) {
              final previous = myUserId;
              unawaited(_tearDownSession(clearUserId: previous));
              _userIdCompleter = Completer<UserId>();
            } else {
              assert(false, "UserId(null => null) transformation, should not be possible");
            }
          } else {
            if (_userIdCompleter.isCompleted) {
              // switching from one existing user id to another.
              final previous = myUserId;
              unawaited(_tearDownSession(clearUserId: previous));
              _userIdCompleter = Completer<UserId>();
              Future(() => reloadMyPosts());
            }
            _attachWatch(userId);
            _userIdCompleter.complete(userId);
            unawaited(reloadMyPosts());
          }
          myUserId = userId;
        });
  }

  @override
  ValueStream<ValueState<Posts>> get myPosts => _myPostsSubject.stream;

  @override
  Future<ValueState<Posts>> reloadMyPosts() async {
    final existing = _reloadCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = _reloadCompleter = Completer<ValueState<Posts>>();
    _isSyncing = true;
    _syncError = null;
    _emit();

    try {
      final userId = await _userIdCompleter.future;
      final posts = await _apiClient.getPostsForUser(userId: UserIdDto(userId.toWire));
      if (posts.isError) {
        _syncError = posts.requiredError;
      } else {
        final local = posts.requiredValue.posts.map((e) => e.toLocalPostDto()).toList();
        await _localStore.replacePostsForUser(userId.toWire, local);
        // Watch may lag one event; apply network result immediately for callers awaiting reload.
        _cachedPosts = Posts(items: local.map((e) => e.toPost()).sortedById());
      }
    } catch (e) {
      _syncError = MyError.from(e);
    } finally {
      _isSyncing = false;
      _emit();
      completer.complete(_myPostsSubject.value);
      _reloadCompleter = null;
    }

    return completer.future;
  }

  void _attachWatch(UserId userId) {
    unawaited(_watchSub?.cancel());
    _watchSub = _localStore.watchPostsForUser(userId.toWire).listen((rows) {
      // Ignore the initial empty emission until we have a snapshot (or a non-empty cache).
      if (rows.isEmpty && _cachedPosts == null) {
        return;
      }
      _cachedPosts = Posts(items: rows.map((e) => e.toPost()).sortedById());
      _emit();
    });
  }

  Future<void> _tearDownSession({UserId? clearUserId}) async {
    await _watchSub?.cancel();
    _watchSub = null;
    _cachedPosts = null;
    _isSyncing = false;
    _syncError = null;
    _myPostsSubject.value = ValueState.empty();
    if (clearUserId != null) {
      await _localStore.clearUserData(clearUserId.toWire);
    }
  }

  void _emit() {
    final posts = _cachedPosts;
    if (_isSyncing) {
      _myPostsSubject.value = ValueState.loading(posts);
      return;
    }
    if (_syncError != null) {
      _myPostsSubject.value = ValueState.loadFailed(_syncError!, posts);
      return;
    }
    if (posts != null) {
      _myPostsSubject.value = ValueState.loaded(posts);
      return;
    }
    _myPostsSubject.value = ValueState.empty();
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
  );
}

extension on Iterable<Post> {
  List<Post> sortedById() => [...this]..sort((a, b) => a.id.stringValue.compareTo(b.id.stringValue));
}
