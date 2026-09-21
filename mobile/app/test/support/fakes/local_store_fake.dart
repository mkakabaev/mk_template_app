import 'dart:async';

import 'package:app/services/local_store/local_store.dart';
import 'package:rxdart/rxdart.dart';

/// In-memory [LocalStore] for unit tests.
class FakeLocalStore implements LocalStore {
  final _usersById = <int, LocalUserDto>{};
  final _postsByUser = <int, List<LocalPostDto>>{};
  final _commentsByPost = <int, List<LocalCommentDto>>{};
  final _postsControllers = <int, BehaviorSubject<List<LocalPostDto>>>{};
  final _commentsControllers = <int, BehaviorSubject<List<LocalCommentDto>>>{};

  var clearUserDataCalls = <int>[];
  var closed = false;

  BehaviorSubject<List<LocalPostDto>> _postsSubject(int userId) => _postsControllers.putIfAbsent(
    userId,
    () => BehaviorSubject<List<LocalPostDto>>.seeded(List.unmodifiable(_postsByUser[userId] ?? const [])),
  );

  BehaviorSubject<List<LocalCommentDto>> _commentsSubject(int postId) => _commentsControllers.putIfAbsent(
    postId,
    () => BehaviorSubject<List<LocalCommentDto>>.seeded(List.unmodifiable(_commentsByPost[postId] ?? const [])),
  );

  @override
  Future<LocalUserDto?> getUser(int userId) async => _usersById[userId];

  @override
  Future<void> replaceUser(LocalUserDto user) async {
    _usersById[user.id] = user;
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(int userId) => _postsSubject(userId).stream;

  @override
  Future<List<LocalPostDto>> getPostsForUser(int userId) async => List.unmodifiable(_postsByUser[userId] ?? const []);

  @override
  Future<void> replacePostsForUser(int userId, List<LocalPostDto> posts) async {
    _postsByUser[userId] = List.of(posts);
    _postsSubject(userId).add(List.unmodifiable(posts));
  }

  @override
  Stream<List<LocalCommentDto>> watchCommentsForPost(int postId) => _commentsSubject(postId).stream;

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(int postId) async =>
      List.unmodifiable(_commentsByPost[postId] ?? const []);

  @override
  Future<void> replaceCommentsForPost(int postId, List<LocalCommentDto> comments) async {
    _commentsByPost[postId] = List.of(comments);
    _commentsSubject(postId).add(List.unmodifiable(comments));
  }

  @override
  Future<void> clearUserData(int userId) async {
    clearUserDataCalls.add(userId);
    _usersById.remove(userId);
    final postIds = (_postsByUser[userId] ?? const []).map((p) => p.id).toList();
    _postsByUser.remove(userId);
    _postsSubject(userId).add(const []);
    for (final postId in postIds) {
      _commentsByPost.remove(postId);
      _commentsSubject(postId).add(const []);
    }
  }

  @override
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

  void seedPosts(int userId, List<LocalPostDto> posts) {
    _postsByUser[userId] = List.of(posts);
    _postsSubject(userId).add(List.unmodifiable(posts));
  }

  void seedComments(int postId, List<LocalCommentDto> comments) {
    _commentsByPost[postId] = List.of(comments);
    _commentsSubject(postId).add(List.unmodifiable(comments));
  }
}
