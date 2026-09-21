import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [CachedPosts, CachedComments, CachedUsers])
class LocalStoreDatabase extends _$LocalStoreDatabase {
  LocalStoreDatabase([QueryExecutor? executor]) : super(executor ?? _openExecutor());

  @visibleForTesting
  LocalStoreDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(cachedUsers);
      }
    },
  );

  static QueryExecutor _openExecutor() {
    return driftDatabase(name: 'local_store');
  }
}
