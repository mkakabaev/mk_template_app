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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {},
  );

  static QueryExecutor _openExecutor() {
    return driftDatabase(name: fileName);
  }
}
