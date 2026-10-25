import 'package:drift/drift.dart';
import 'package:local_store/src/local_store.dart';
import 'package:path/path.dart' as p;

import 'package:core/core.dart';

import 'database.dart';

class DriftLocalStore with LoggerObject implements LocalStore {
  final String? _documentsDirectoryPath;
  final LocalStoreDatabase _db;

  @override
  Tags get logTags => const Tags('DriftLocalStore');

  DriftLocalStore({String? documentsDirectoryPath, LocalStoreDatabase? database})
    : _documentsDirectoryPath = documentsDirectoryPath,
      _db = database ?? LocalStoreDatabase() {
    if (_documentsDirectoryPath != null) {
      _logDatabasePathOnStart();
    }
  }

  @override
  Future<void> close() => _db.close();

  @override
  Future<LocalUserDto?> getUser(String userId) async {
    final table = _db.userTable;
    final row = await (_db.select(table)..where((t) => t.id.equals(userId))).getSingleOrNull();
    return row == null ? null : _userFromRow(row);
  }

  @override
  Future<void> replaceUser(LocalUserDto user) {
    final table = _db.userTable;
    return _db.into(table).insertOnConflictUpdate(_userCompanion(user));
  }

  @override
  Future<List<LocalUserDto>> getUsers() async {
    final table = _db.userTable;
    final rows = await _db.select(table).get();
    return rows.map(_userFromRow).toList();
  }

  @override
  Future<void> replaceUsers(List<LocalUserDto> users) {
    return _db.transaction(() async {
      final table = _db.userTable;
      await _db.delete(table).go();
      if (users.isEmpty) {
        return;
      }
      await _db.batch((batch) {
        batch.insertAll(table, users.map(_userCompanion));
      });
    });
  }

  @override
  Stream<List<LocalPostDto>> watchPostsForUser(String userId) {
    final table = _db.postTable;
    final query = _db.select(table)..where((t) => t.userId.equals(userId));
    return query.watch().map((rows) => rows.map(_postFromRow).toList());
  }

  @override
  Future<List<LocalPostDto>> getPostsForUser(String userId) async {
    final table = _db.postTable;
    final query = _db.select(table)..where((t) => t.userId.equals(userId));
    final rows = await query.get();
    return rows.map(_postFromRow).toList();
  }

  @override
  Future<void> replacePostsForUser(String userId, List<LocalPostDto> posts) {
    return _db.transaction(() async {
      final table = _db.postTable;
      await (_db.delete(table)..where((t) => t.userId.equals(userId))).go();
      if (posts.isEmpty) {
        return;
      }
      await _db.batch((batch) {
        batch.insertAll(
          _db.postTable,
          posts.map(
            (p) => PostTableCompanion.insert(
              id: p.id,
              userId: p.userId,
              title: p.title,
              body: p.body,
              tags: p.tags,
              commentsCount: p.commentsCount,
              likesCount: Value(p.likesCount),
              likedByMe: Value(p.likedByMe),
              updatedAt: Value(p.updatedAt),
            ),
          ),
        );
      });
    });
  }

  @override
  Future<void> patchPostLikes({required String postId, required int likesCount, required bool likedByMe}) {
    final table = _db.postTable;
    return (_db.update(table)..where((row) => row.id.equals(postId))).write(
      PostTableCompanion(likesCount: Value(likesCount), likedByMe: Value(likedByMe)),
    );
  }

  @override
  Stream<List<LocalCommentDto>> watchCommentsForPost(String postId) {
    final table = _db.commentTable;
    final query = _db.select(table)..where((t) => t.postId.equals(postId));
    return query.watch().map((rows) => rows.map(_commentFromRow).toList());
  }

  @override
  Future<List<LocalCommentDto>> getCommentsForPost(String postId) async {
    final table = _db.commentTable;
    final query = _db.select(table)..where((t) => t.postId.equals(postId));
    final rows = await query.get();
    return rows.map(_commentFromRow).toList();
  }

  @override
  Future<void> replaceCommentsForPost(String postId, List<LocalCommentDto> comments) {
    return _db.transaction(() async {
      final table = _db.commentTable;
      await (_db.delete(table)..where((t) => t.postId.equals(postId))).go();
      if (comments.isEmpty) {
        return;
      }
      await _db.batch((batch) {
        batch.insertAll(
          _db.commentTable,
          comments.map(
            (c) => CommentTableCompanion.insert(
              id: c.id,
              postId: c.postId,
              userId: c.userId,
              body: c.body,
              username: c.username,
              likesCount: Value(c.likesCount),
              likedByMe: Value(c.likedByMe),
              updatedAt: Value(c.updatedAt),
            ),
          ),
        );
      });
    });
  }

  @override
  Future<void> patchCommentLikes({required String commentId, required int likesCount, required bool likedByMe}) {
    final table = _db.commentTable;
    return (_db.update(table)..where((row) => row.id.equals(commentId))).write(
      CommentTableCompanion(likesCount: Value(likesCount), likedByMe: Value(likedByMe)),
    );
  }

  @override
  Future<void> clearUserData(String userId) {
    return _db.transaction(() async {
      final (userTable, postTable, commentTable) = (_db.userTable, _db.postTable, _db.commentTable);
      final postIds =
          (await (_db.selectOnly(postTable)
                    ..addColumns([postTable.id])
                    ..where(postTable.userId.equals(userId)))
                  .map((row) => row.read(postTable.id))
                  .get())
              .nonNulls
              .toList();

      if (postIds.isNotEmpty) {
        await (_db.delete(commentTable)..where((t) => t.postId.isIn(postIds))).go();
      }
      await (_db.delete(postTable)..where((t) => t.userId.equals(userId))).go();
      await (_db.delete(userTable)..where((t) => t.id.equals(userId))).go();
    });
  }

  void _logDatabasePathOnStart() {
    final documentsDirectoryPath = _documentsDirectoryPath;
    if (documentsDirectoryPath == null) {
      return;
    }
    log('Database path: ${p.join(documentsDirectoryPath, '${LocalStoreDatabase.fileName}.sqlite')}');
  }

  UserTableCompanion _userCompanion(LocalUserDto user) => UserTableCompanion.insert(
    id: user.id,
    username: user.username,
    firstName: user.firstName,
    lastName: user.lastName,
    imageUrl: Value(user.imageUrl),
    updatedAt: Value(user.updatedAt),
  );

  LocalUserDto _userFromRow(UserRow row) => LocalUserDto(
    id: row.id,
    username: row.username,
    firstName: row.firstName,
    lastName: row.lastName,
    imageUrl: row.imageUrl,
    updatedAt: row.updatedAt,
  );

  LocalPostDto _postFromRow(PostRow row) => LocalPostDto(
    id: row.id,
    userId: row.userId,
    title: row.title,
    body: row.body,
    tags: row.tags,
    commentsCount: row.commentsCount,
    likesCount: row.likesCount,
    likedByMe: row.likedByMe,
    updatedAt: row.updatedAt,
  );

  LocalCommentDto _commentFromRow(CommentRow row) => LocalCommentDto(
    id: row.id,
    postId: row.postId,
    userId: row.userId,
    body: row.body,
    username: row.username,
    likesCount: row.likesCount,
    likedByMe: row.likedByMe,
    updatedAt: row.updatedAt,
  );
}
