import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;

import 'package:app/app_runtime.dart';
import 'package:app/services/local_store/local_store.dart';
import 'package:core/core.dart';

import 'hive_dto_codecs.dart';

class HiveLocalStore with LoggerObject implements LocalStore {
  static const String _subdirectory = 'local_store_hive';
  static const String _usersBoxName = 'users';
  static const String _postsBoxName = 'posts_by_user';
  static const String _commentsBoxName = 'comments_by_post';

  static var _hiveInitialized = false;

  final AppRuntime? _appRuntime;
  final _usersBox = _Box();
  final _postsBox = _Box();
  final _commentsBox = _Box();
  Future<void>? _openFuture;

  @override
  String get logName => 'HiveLocalStore';

  HiveLocalStore({required AppRuntime appRuntime}) : _appRuntime = appRuntime {
    unawaited(_ensureOpen());
  }

  /// Pre-opened boxes for unit tests (skips [Hive.init] / path logging).
  @visibleForTesting
  HiveLocalStore.forTesting({
    required Box<Object> usersBox,
    required Box<Object> postsBox,
    required Box<Object> commentsBox,
  }) : _appRuntime = null,
       _openFuture = Future.value() {
    _usersBox.value = usersBox;
    _postsBox.value = postsBox;
    _commentsBox.value = commentsBox;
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
    final raw = _usersBox.value.get(userId);
    if (raw is! Map) {
      return null;
    }
    return LocalUserDtoHive.fromHiveMap(raw);
  }

  @override
  Future<void> replaceUser(LocalUserDto user) async {
    await _ensureOpen();
    await _usersBox.value.put(user.id, user.toHiveMap());
  }

  @override
  Future<List<LocalUserDto>> getUsers() async {
    await _ensureOpen();
    return _usersBox.value.values.whereType<Map<dynamic, dynamic>>().map(LocalUserDtoHive.fromHiveMap).toList();
  }

  @override
  Future<void> replaceUsers(List<LocalUserDto> users) async {
    await _ensureOpen();
    final ids = users.map((user) => user.id).toSet();
    final box = _usersBox.value;
    final stale = box.keys.where((key) => !ids.contains(key)).toList();
    if (stale.isNotEmpty) {
      await box.deleteAll(stale);
    }
    if (users.isEmpty) {
      return;
    }
    await box.putAll({for (final user in users) user.id: user.toHiveMap()});
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(String userId) async* {
    await _ensureOpen();
    yield _readPosts(userId);
    yield* _postsBox.value.watch(key: userId).map((_) => _readPosts(userId));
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
      await box.put(userId, posts.map((p) => p.toHiveMap()).toList());
    }
  }

  @override
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in _postsBox.value.keys) {
      final userId = key.toString();
      final posts = _readPosts(userId);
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
    yield _readComments(postId);
    yield* _commentsBox.value.watch(key: postId).map((_) => _readComments(postId));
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
      await box.put(postId, comments.map((c) => c.toHiveMap()).toList());
    }
  }

  @override
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in _commentsBox.value.keys) {
      final postId = key.toString();
      final comments = _readComments(postId);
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
    final postIds = _readPosts(userId).map((p) => p.id).toList();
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

    final runtime = _appRuntime;
    if (runtime == null) {
      throw StateError('HiveLocalStore requires AppRuntime outside tests');
    }

    if (!_hiveInitialized) {
      Hive.init(p.join(runtime.documentsDirectoryPath, _subdirectory));
      _hiveInitialized = true;
    }

    _usersBox.value = await Hive.openBox(_usersBoxName);
    _postsBox.value = await Hive.openBox(_postsBoxName);
    _commentsBox.value = await Hive.openBox(_commentsBoxName);

    log('Hive path: ${p.join(runtime.documentsDirectoryPath, _subdirectory)}');
  }

  List<LocalPostDto> _readPosts(String userId) {
    final raw = _postsBox.value.get(userId);
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<Map<dynamic, dynamic>>().map(LocalPostDtoHive.fromHiveMap).toList();
  }

  List<LocalCommentDto> _readComments(String postId) {
    final raw = _commentsBox.value.get(postId);
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<Map<dynamic, dynamic>>().map(LocalCommentDtoHive.fromHiveMap).toList();
  }
}

class _Box {
  Box<Object>? _value;

  bool get isInitialized => _value != null;

  Box<Object> get value {
    final box = _value;
    if (box == null) {
      throw StateError('Box not initialized');
    }
    return box;
  }

  set value(Box<Object>? value) {
    _value = value;
  }

  Future<void> close() async {
    await _value?.close();
    _value = null;
  }
}
