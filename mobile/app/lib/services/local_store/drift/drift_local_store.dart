import 'package:drift/drift.dart';

import 'package:app/services/local_store/local_store.dart';

import 'database.dart';

class DriftLocalStore implements LocalStore {
  final LocalStoreDatabase _db;

  DriftLocalStore({LocalStoreDatabase? database}) : _db = database ?? LocalStoreDatabase();

  @override
  Future<LocalUserDto?> getUser(int userId) async {
    final row = await (_db.select(_db.cachedUsers)..where((t) => t.id.equals(userId))).getSingleOrNull();
    return row == null ? null : _userFromRow(row);
  }

  @override
  Future<void> replaceUser(LocalUserDto user) {
    return _db
        .into(_db.cachedUsers)
        .insertOnConflictUpdate(
          CachedUsersCompanion.insert(
            id: Value(user.id),
            username: user.username,
            firstName: user.firstName,
            lastName: user.lastName,
            imageUrl: Value(user.imageUrl),
            updatedAt: Value(user.updatedAt),
          ),
        );
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(int userId) {
    final query = _db.select(_db.cachedPosts)..where((t) => t.userId.equals(userId));
    return query.watch().map((rows) => rows.map(_postFromRow).toList());
  }

  @override
  Future<List<LocalPostDto>> getPostsForUser(int userId) async {
    final query = _db.select(_db.cachedPosts)..where((t) => t.userId.equals(userId));
    final rows = await query.get();
    return rows.map(_postFromRow).toList();
  }

  @override
  Future<void> replacePostsForUser(int userId, List<LocalPostDto> posts) {
    return _db.transaction(() async {
      await (_db.delete(_db.cachedPosts)..where((t) => t.userId.equals(userId))).go();
      if (posts.isEmpty) {
        return;
      }
      await _db.batch((batch) {
        batch.insertAll(
          _db.cachedPosts,
          posts.map(
            (p) => CachedPostsCompanion.insert(
              id: Value(p.id),
              userId: p.userId,
              title: p.title,
              body: p.body,
              tags: p.tags,
              commentsCount: p.commentsCount,
              updatedAt: Value(p.updatedAt),
            ),
          ),
        );
      });
    });
  }

  @override
  Stream<List<LocalCommentDto>> watchCommentsForPost(int postId) {
    final query = _db.select(_db.cachedComments)..where((t) => t.postId.equals(postId));
    return query.watch().map((rows) => rows.map(_commentFromRow).toList());
  }

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(int postId) async {
    final query = _db.select(_db.cachedComments)..where((t) => t.postId.equals(postId));
    final rows = await query.get();
    return rows.map(_commentFromRow).toList();
  }

  @override
  Future<void> replaceCommentsForPost(int postId, List<LocalCommentDto> comments) {
    return _db.transaction(() async {
      await (_db.delete(_db.cachedComments)..where((t) => t.postId.equals(postId))).go();
      if (comments.isEmpty) {
        return;
      }
      await _db.batch((batch) {
        batch.insertAll(
          _db.cachedComments,
          comments.map(
            (c) => CachedCommentsCompanion.insert(
              id: Value(c.id),
              postId: c.postId,
              userId: c.userId,
              body: c.body,
              username: c.username,
              updatedAt: Value(c.updatedAt),
            ),
          ),
        );
      });
    });
  }

  @override
  Future<void> clearUserData(int userId) {
    return _db.transaction(() async {
      final postIds =
          await (_db.selectOnly(_db.cachedPosts)
                ..addColumns([_db.cachedPosts.id])
                ..where(_db.cachedPosts.userId.equals(userId)))
              .map((row) => row.read(_db.cachedPosts.id)!)
              .get();

      if (postIds.isNotEmpty) {
        await (_db.delete(_db.cachedComments)..where((t) => t.postId.isIn(postIds))).go();
      }
      await (_db.delete(_db.cachedPosts)..where((t) => t.userId.equals(userId))).go();
      await (_db.delete(_db.cachedUsers)..where((t) => t.id.equals(userId))).go();
    });
  }

  @override
  Future<void> close() => _db.close();

  LocalUserDto _userFromRow(CachedUser row) => LocalUserDto(
    id: row.id,
    username: row.username,
    firstName: row.firstName,
    lastName: row.lastName,
    imageUrl: row.imageUrl,
    updatedAt: row.updatedAt,
  );

  LocalPostDto _postFromRow(CachedPost row) => LocalPostDto(
    id: row.id,
    userId: row.userId,
    title: row.title,
    body: row.body,
    tags: row.tags,
    commentsCount: row.commentsCount,
    updatedAt: row.updatedAt,
  );

  LocalCommentDto _commentFromRow(CachedComment row) => LocalCommentDto(
    id: row.id,
    postId: row.postId,
    userId: row.userId,
    body: row.body,
    username: row.username,
    updatedAt: row.updatedAt,
  );
}
