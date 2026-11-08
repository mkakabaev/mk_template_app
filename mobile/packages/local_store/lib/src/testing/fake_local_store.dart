import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';

import '../local_store.dart';

/// In-memory [LocalStore] for unit tests.
class FakeLocalStore implements LocalStore {
  final _usersById = <String, LocalUserDto>{};
  final _postsByUser = <String, List<LocalPostDto>>{};
  final _commentsByPost = <String, List<LocalCommentDto>>{};
  final _postsControllers = <String, BehaviorSubject<List<LocalPostDto>>>{};
  final _commentsControllers = <String, BehaviorSubject<List<LocalCommentDto>>>{};

  var clearAllCalls = 0;
  var closed = false;

  BehaviorSubject<List<LocalPostDto>> _postsSubject(String userId) => _postsControllers.putIfAbsent(
    userId,
    () => BehaviorSubject<List<LocalPostDto>>.seeded(List.unmodifiable(_postsByUser[userId] ?? const [])),
  );

  BehaviorSubject<List<LocalCommentDto>> _commentsSubject(String postId) => _commentsControllers.putIfAbsent(
    postId,
    () => BehaviorSubject<List<LocalCommentDto>>.seeded(List.unmodifiable(_commentsByPost[postId] ?? const [])),
  );

  @override
  Future<LocalUserDto?> getUser(String userId) async => _usersById[userId];

  @override
  Future<void> replaceUser(LocalUserDto user) async {
    _usersById[user.id] = user;
  }

  @override
  Future<List<LocalUserDto>> getUsers() async => List.unmodifiable(_usersById.values);

  @override
  Future<void> replaceUsers(List<LocalUserDto> users) async {
    _usersById
      ..clear()
      ..addEntries(users.map((user) => MapEntry(user.id, user)));
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(String userId) => _postsSubject(userId).stream;

  @override
  Future<List<LocalPostDto>> getPostsForUser(String userId) async =>
      List.unmodifiable(_postsByUser[userId] ?? const []);

  @override
  Future<void> replacePostsForUser(String userId, List<LocalPostDto> posts) async {
    _postsByUser[userId] = List.of(posts);
    _postsSubject(userId).add(List.unmodifiable(posts));
  }

  @override
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe}) async {
    for (final entry in _postsByUser.entries.toList()) {
      final index = entry.value.indexWhere((post) => post.id == postId);
      if (index < 0) {
        continue;
      }
      final next = [...entry.value];
      next[index] = next[index].copyWith(likesCount: likesCount, likedByMe: likedByMe);
      await replacePostsForUser(entry.key, next);
    }
  }

  @override
  Stream<List<LocalCommentDto>> watchCommentsForPost(String postId) => _commentsSubject(postId).stream;

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(String postId) async =>
      List.unmodifiable(_commentsByPost[postId] ?? const []);

  @override
  Future<void> replaceCommentsForPost(String postId, List<LocalCommentDto> comments) async {
    _commentsByPost[postId] = List.of(comments);
    _commentsSubject(postId).add(List.unmodifiable(comments));
  }

  @override
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe}) async {
    for (final entry in _commentsByPost.entries.toList()) {
      final index = entry.value.indexWhere((comment) => comment.id == commentId);
      if (index < 0) {
        continue;
      }
      final next = [...entry.value];
      next[index] = next[index].copyWith(likesCount: likesCount, likedByMe: likedByMe);
      await replaceCommentsForPost(entry.key, next);
    }
  }

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
    _usersById.clear();
    final userIds = _postsByUser.keys.toList();
    _postsByUser.clear();
    for (final userId in {...userIds, ..._postsControllers.keys}) {
      _postsSubject(userId).add(const []);
    }
    final postIds = _commentsByPost.keys.toList();
    _commentsByPost.clear();
    for (final postId in {...postIds, ..._commentsControllers.keys}) {
      _commentsSubject(postId).add(const []);
    }
  }

  @visibleForTesting
  Future<void> close() async {
    closed = true;
    for (final c in _postsControllers.values) {
      await c.close();
    }
    for (final c in _commentsControllers.values) {
      await c.close();
    }
  }

  /// Seed cache without going through replace (simulates prior session).
  void seedUser(LocalUserDto user) {
    _usersById[user.id] = user;
  }

  void seedPosts(String userId, List<LocalPostDto> posts) {
    _postsByUser[userId] = List.of(posts);
    _postsSubject(userId).add(List.unmodifiable(posts));
  }

  void seedComments(String postId, List<LocalCommentDto> comments) {
    _commentsByPost[postId] = List.of(comments);
    _commentsSubject(postId).add(List.unmodifiable(comments));
  }
}
