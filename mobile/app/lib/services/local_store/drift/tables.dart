import 'dart:convert';

import 'package:drift/drift.dart';

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    if (decoded is! List) {
      return const [];
    }
    return decoded.map((e) => e.toString()).toList();
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

class CachedPosts extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get tags => text().map(const StringListConverter())();
  IntColumn get commentsCount => integer()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedComments extends Table {
  IntColumn get id => integer()();
  IntColumn get postId => integer()();
  IntColumn get userId => integer()();
  TextColumn get body => text()();
  TextColumn get username => text()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedUsers extends Table {
  IntColumn get id => integer()();
  TextColumn get username => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get imageUrl => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
