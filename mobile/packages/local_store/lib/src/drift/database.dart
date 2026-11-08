import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [PostTable, CommentTable, UserTable])
class LocalStoreDatabase extends _$LocalStoreDatabase {
  static const String fileName = 'local_store';

  LocalStoreDatabase([QueryExecutor? executor]) : super(executor ?? _openExecutor());

  @visibleForTesting
  LocalStoreDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(postTable, postTable.likesCount);
        await m.addColumn(postTable, postTable.likedByMe);

        await m.addColumn(commentTable, commentTable.likesCount);
        await m.addColumn(commentTable, commentTable.likedByMe);
      }
      if (from >= 3 && from < 4) {
        await m.database.customStatement('DROP TABLE IF EXISTS cache_viewer');
      }
    },
  );

  static QueryExecutor _openExecutor() {
    return driftDatabase(name: fileName);
  }
}
