import 'dart:async';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path/path.dart' as p;

import 'package:core/core.dart';
import 'package:local_store/src/local_store.dart';

import 'hive_adapters.dart';
import 'hive_registrar.g.dart';

class HiveLocalStore with LoggerObject implements LocalStore {
  static var _hiveInitialized = false;

  final String? _documentsDirectoryPath;
  final _Box<LocalUserDto> _usersBox;
  final _Box<LocalPostsByUser> _postsBox;
  final _Box<LocalCommentsByPost> _commentsBox;
  Future<void>? _openFuture;

  @override
  final Tags logTags;

  HiveLocalStore._({
    required this.logTags,
    required String? documentsDirectoryPath,
    bool openOnConstruct = true,
  }) : _documentsDirectoryPath = documentsDirectoryPath,
       _usersBox = .new(logTags, 'users'),
       _postsBox = .new(logTags, 'posts_by_user'),
       _commentsBox = .new(logTags, 'comments_by_post') {
    if (openOnConstruct) {
      unawaited(_ensureOpen());
    }
  }

  factory HiveLocalStore({required String documentsDirectoryPath}) {
    return ._(logTags: const Tags('HiveLocalStore'), documentsDirectoryPath: documentsDirectoryPath);
  }

  /// Pre-opened boxes for unit tests (skips [IsolatedHive.init] / path logging).
  @visibleForTesting
  factory HiveLocalStore.forTesting({
    required IsolatedBox<LocalUserDto> usersBox,
    required IsolatedBox<LocalPostsByUser> postsBox,
    required IsolatedBox<LocalCommentsByPost> commentsBox,
  }) {
    final HiveLocalStore result;
    result = ._(
      logTags: const Tags.fromList(['Testing', 'HiveLocalStore']),
      documentsDirectoryPath: null,
      openOnConstruct: false,
    );
    result._usersBox.value = usersBox;
    result._postsBox.value = postsBox;
    result._commentsBox.value = commentsBox;
    result._openFuture = Future.value();
    return result;
  }

  @override
  Future<void> close() async {
    await _openFuture;
    await (_usersBox.close(), _postsBox.close(), _commentsBox.close()).wait;
    _openFuture = null;
  }

  @override
  Future<LocalUserDto?> getUser(String userId) async {
    await _ensureOpen();
    return _usersBox.value.get(userId);
  }

  @override
  Future<void> replaceUser(LocalUserDto user) async {
    await _ensureOpen();
    await _usersBox.value.put(user.id, user);
  }

  @override
  Future<List<LocalUserDto>> getUsers() async {
    await _ensureOpen();
    return (await _usersBox.value.values).toList();
  }

  @override
  Future<void> replaceUsers(List<LocalUserDto> users) async {
    await _ensureOpen();
    final ids = users.map((user) => user.id).toSet();
    final box = _usersBox.value;
    final stale = (await box.keys).where((key) => !ids.contains(key)).toList();
    if (stale.isNotEmpty) {
      await box.deleteAll(stale);
    }
    if (users.isEmpty) {
      return;
    }
    await box.putAll({for (final user in users) user.id: user});
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(String userId) async* {
    await _ensureOpen();
    yield await _readPosts(userId);
    yield* _postsBox.value.watch(key: userId).asyncMap((_) => _readPosts(userId));
  }

  @override
  Future<List<LocalPostDto>> getPostsForUser(String userId) async {
    await _ensureOpen();
    return _readPosts(userId);
  }

  @override
  Future<void> replacePostsForUser(String userId, List<LocalPostDto> posts) async {
    await _ensureOpen();

    final box = _postsBox.value;
    if (posts.isEmpty) {
      await box.delete(userId);
    } else {
      await box.put(userId, LocalPostsByUser(posts));
    }
  }

  @override
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in await _postsBox.value.keys) {
      final userId = key.toString();
      final posts = await _readPosts(userId);
      final index = posts.indexWhere((post) => post.id == postId);
      if (index < 0) {
        continue;
      }
      final next = [...posts];
      next[index] = next[index].copyWith(likesCount: likesCount, likedByMe: likedByMe);
      await replacePostsForUser(userId, next);
    }
  }

  @override
  Stream<List<LocalCommentDto>> watchCommentsForPost(String postId) async* {
    await _ensureOpen();
    yield await _readComments(postId);
    yield* _commentsBox.value.watch(key: postId).asyncMap((_) => _readComments(postId));
  }

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(String postId) async {
    await _ensureOpen();
    return _readComments(postId);
  }

  @override
  Future<void> replaceCommentsForPost(String postId, List<LocalCommentDto> comments) async {
    await _ensureOpen();
    final box = _commentsBox.value;
    if (comments.isEmpty) {
      await box.delete(postId);
    } else {
      await box.put(postId, LocalCommentsByPost(comments));
    }
  }

  @override
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in await _commentsBox.value.keys) {
      final postId = key.toString();
      final comments = await _readComments(postId);
      final index = comments.indexWhere((comment) => comment.id == commentId);
      if (index < 0) {
        continue;
      }
      final next = [...comments];
      next[index] = next[index].copyWith(likesCount: likesCount, likedByMe: likedByMe);
      await replaceCommentsForPost(postId, next);
    }
  }

  @override
  Future<void> clearUserData(String userId) async {
    await _ensureOpen();
    final postIds = (await _readPosts(userId)).map((p) => p.id).toList();
    for (final postId in postIds) {
      await _commentsBox.value.delete(postId);
    }
    await _postsBox.value.delete(userId);
    await _usersBox.value.delete(userId);
  }

  Future<void> _ensureOpen() {
    return _openFuture ??= _openBoxes();
  }

  Future<void> _openBoxes() async {
    if (_usersBox.isInitialized && _postsBox.isInitialized && _commentsBox.isInitialized) {
      return;
    }

    final documentsDirectoryPath = _documentsDirectoryPath;
    if (documentsDirectoryPath == null) {
      throw StateError('HiveLocalStore requires documentsDirectoryPath outside tests');
    }

    final path = p.join(documentsDirectoryPath, 'local_store_hive');
    log('Storage: $path');

    if (!_hiveInitialized) {
      await IsolatedHive.init(path, isolateNameServer: hiveIsolateNameServer);
      registerHiveLocalStoreAdapters();
      _hiveInitialized = true;
    }

    await _usersBox.open();
    await _postsBox.open();
    await _commentsBox.open();
  }

  Future<List<LocalPostDto>> _readPosts(String userId) async {
    final stored = await _postsBox.value.get(userId);
    return stored?.posts ?? const [];
  }

  Future<List<LocalCommentDto>> _readComments(String postId) async {
    final stored = await _commentsBox.value.get(postId);
    return stored?.comments ?? const [];
  }
}

@visibleForTesting
void registerHiveLocalStoreAdapters() {
  if (IsolatedHive.isAdapterRegistered(LocalUserDtoAdapter().typeId)) {
    return;
  }
  IsolatedHive.registerAdapters();
}

@visibleForTesting
const IsolateNameServer hiveIsolateNameServer = _FlutterIsolateNameServer();

final class _FlutterIsolateNameServer implements IsolateNameServer {
  const _FlutterIsolateNameServer();

  @override
  // ignore: avoid-dynamic
  dynamic lookupPortByName(String name) => ui.IsolateNameServer.lookupPortByName(name);

  @override
  // ignore: avoid-dynamic
  bool registerPortWithName(dynamic port, String name) =>
      ui.IsolateNameServer.registerPortWithName(port as SendPort, name);

  @override
  bool removePortNameMapping(String name) => ui.IsolateNameServer.removePortNameMapping(name);
}

class _Box<T> with LoggerObject {
  IsolatedBox<T>? _value;
  final String name;

  @override
  final Tags logTags;

  _Box(Tags parentTags, this.name) : logTags = parentTags + 'Box($name)';

  bool get isInitialized => _value != null;

  IsolatedBox<T> get value {
    final box = _value;
    if (box == null) {
      throw StateError('Box not initialized');
    }
    return box;
  }

  set value(IsolatedBox<T>? value) {
    _value = value;
  }

  Future<void> open() async {
    try {
      _value = await IsolatedHive.openBox<T>(name);
    } catch (e) {
      log('Failed to open box: $e', error: e);
      rethrow;
    }
  }

  Future<void> close() async {
    await _value?.close();
    _value = null;
  }
}
