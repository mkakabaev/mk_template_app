import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;

import 'package:app/app_runtime.dart';
import 'package:app/services/local_store/local_store.dart';

import 'hive_dto_codecs.dart';

/// Hive CE [LocalStore]: one box entry per user / post scope (list replace).
class HiveLocalStore with LoggerObject implements LocalStore {
  static const String subdirectory = 'local_store_hive';
  static const String usersBoxName = 'users';
  static const String postsBoxName = 'posts_by_user';
  static const String commentsBoxName = 'comments_by_post';

  static var _hiveInitialized = false;

  final AppRuntime? _appRuntime;
  Box<dynamic>? _usersBox;
  Box<dynamic>? _postsBox;
  Box<dynamic>? _commentsBox;
  Future<void>? _openFuture;

  @override
  String get logName => 'HiveLocalStore';

  HiveLocalStore({required AppRuntime appRuntime}) : _appRuntime = appRuntime {
    unawaited(_ensureOpen().then((_) => _logPathOnStart()));
  }

  /// Pre-opened boxes for unit tests (skips [Hive.init] / path logging).
  @visibleForTesting
  HiveLocalStore.forTesting({
    required Box<dynamic> usersBox,
    required Box<dynamic> postsBox,
    required Box<dynamic> commentsBox,
  }) : _appRuntime = null,
       _usersBox = usersBox,
       _postsBox = postsBox,
       _commentsBox = commentsBox,
       _openFuture = Future.value();

  @override
  Future<void> close() async {
    await _openFuture;
    await _usersBox?.close();
    await _postsBox?.close();
    await _commentsBox?.close();
    _usersBox = null;
    _postsBox = null;
    _commentsBox = null;
    _openFuture = null;
  }

  @override
  Future<LocalUserDto?> getUser(String userId) async {
    await _ensureOpen();
    final raw = _usersBox!.get(userId);
    if (raw is! Map) {
      return null;
    }
    return LocalUserDtoHive.fromHiveMap(raw);
  }

  @override
  Future<void> replaceUser(LocalUserDto user) async {
    await _ensureOpen();
    await _usersBox!.put(user.id, user.toHiveMap());
  }

  @override
  Future<List<LocalUserDto>> getUsers() async {
    await _ensureOpen();
    return _usersBox!.values.whereType<Map>().map(LocalUserDtoHive.fromHiveMap).toList();
  }

  @override
  Future<void> replaceUsers(List<LocalUserDto> users) async {
    await _ensureOpen();
    final ids = users.map((user) => user.id).toSet();
    final stale = _usersBox!.keys.where((key) => !ids.contains(key)).toList();
    if (stale.isNotEmpty) {
      await _usersBox!.deleteAll(stale);
    }
    if (users.isEmpty) {
      return;
    }
    await _usersBox!.putAll({for (final user in users) user.id: user.toHiveMap()});
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(String userId) async* {
    await _ensureOpen();
    yield _readPosts(userId);
    yield* _postsBox!.watch(key: userId).map((_) => _readPosts(userId));
  }

  @override
  Future<List<LocalPostDto>> getPostsForUser(String userId) async {
    await _ensureOpen();
    return _readPosts(userId);
  }

  @override
  Future<void> replacePostsForUser(String userId, List<LocalPostDto> posts) async {
    await _ensureOpen();
    if (posts.isEmpty) {
      await _postsBox!.delete(userId);
    } else {
      await _postsBox!.put(userId, posts.map((p) => p.toHiveMap()).toList());
    }
  }

  @override
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in _postsBox!.keys) {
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
    yield* _commentsBox!.watch(key: postId).map((_) => _readComments(postId));
  }

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(String postId) async {
    await _ensureOpen();
    return _readComments(postId);
  }

  @override
  Future<void> replaceCommentsForPost(String postId, List<LocalCommentDto> comments) async {
    await _ensureOpen();
    if (comments.isEmpty) {
      await _commentsBox!.delete(postId);
    } else {
      await _commentsBox!.put(postId, comments.map((c) => c.toHiveMap()).toList());
    }
  }

  @override
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe}) async {
    await _ensureOpen();
    for (final key in _commentsBox!.keys) {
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
      await _commentsBox!.delete(postId);
    }
    await _postsBox!.delete(userId);
    await _usersBox!.delete(userId);
  }

  Future<void> _ensureOpen() {
    return _openFuture ??= _openBoxes();
  }

  Future<void> _openBoxes() async {
    if (_usersBox != null && _postsBox != null && _commentsBox != null) {
      return;
    }
    final runtime = _appRuntime;
    if (runtime == null) {
      throw StateError('HiveLocalStore requires AppRuntime outside tests');
    }
    if (!_hiveInitialized) {
      Hive.init(p.join(runtime.documentsDirectoryPath, subdirectory));
      _hiveInitialized = true;
    }
    _usersBox = await Hive.openBox<dynamic>(usersBoxName);
    _postsBox = await Hive.openBox<dynamic>(postsBoxName);
    _commentsBox = await Hive.openBox<dynamic>(commentsBoxName);
  }

  List<LocalPostDto> _readPosts(String userId) {
    final raw = _postsBox!.get(userId);
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<Map>().map(LocalPostDtoHive.fromHiveMap).toList();
  }

  List<LocalCommentDto> _readComments(String postId) {
    final raw = _commentsBox!.get(postId);
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<Map>().map(LocalCommentDtoHive.fromHiveMap).toList();
  }

  void _logPathOnStart() {
    final runtime = _appRuntime;
    if (runtime == null) {
      return;
    }
    log('Hive path: ${p.join(runtime.documentsDirectoryPath, subdirectory)}');
  }
}
