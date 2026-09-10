import 'dart:async';

import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart' as mk_kit;

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/posts.dart';
import '../../domain/repositories/posts_repository.dart';

@LazySingleton(as: PostsRepository)
class PostsRepositoryImpl with LoggerObject implements PostsRepository {
  final _disposeBag = mk_kit.DisposeBag();
  final ApiClient _apiClient;
  late final ValueStateHost<Posts> _myPostsHost;
  var _userIdCompleter = Completer<UserId>();
  UserId? myUserId;

  @override
  String get logName => 'PostsRepositoryImpl';

  PostsRepositoryImpl(this._apiClient, GetMyUserUseCase getMyUserUseCase) {
    _myPostsHost = ValueStateHost(_loadMyPosts);

    // We actually need only valid user id as a signal that session is opened and we can load own posts.
    // So here we subscribe to the user session and wait for the user id to be available. <null> means no session.
    _disposeBag.subscriptions <<
        getMyUserUseCase().map((s) => s.value?.id).listen((userId) {
          // multiple events can be fired, but we need only the difference
          if (myUserId == userId) {
            return;
          }
          if (userId == null) {
            // Some ID => null transformations, i.e. session was ended. Reset the data and start a new session
            if (_userIdCompleter.isCompleted) {
              _myPostsHost.reset();
              _userIdCompleter = Completer<UserId>();
            } else {
              assert(false, "UserId(null => null) transformation, should not be possible");
            }
          } else {
            if (_userIdCompleter.isCompleted) {
              // switching from one existing user id to another.
              // Should never happen in real life but just in case start a new session (marked as completed)
              _userIdCompleter = Completer<UserId>();
              _myPostsHost.reset(); // reset the data
              Future(() => _myPostsHost.reload()); // schedule reloading
            }
            _userIdCompleter.complete(userId);
          }
          myUserId = userId;
        });
  }

  @override
  ValueStream<ValueState<Posts>> get myPosts => _myPostsHost.valueStream;

  @override
  Future<ValueState<Posts>> reloadMyPosts() => _myPostsHost.reload();

  FutureResult<Posts> _loadMyPosts() async {
    try {
      final userId = await _userIdCompleter.future;
      final posts = await _apiClient.getPostsForUser(userId: UserIdDto(userId.toWire));
      return posts.map((dto) => dto.toPosts());
    } catch (e) {
      return Result.error(MyError.from(e));
    }
  }
}

extension on PostDto {
  Post toPost() => Post(
    id: id,
    title: title,
    body: body,
    userId: UserId.fromWire(userId.value),
    tags: tags,
    commentsCount: commentsCount,
  );
}

extension on PostsDto {
  Posts toPosts() => Posts(items: posts.map((e) => e.toPost()).toList());
}
