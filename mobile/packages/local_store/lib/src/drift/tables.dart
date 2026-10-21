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

@DataClassName('PostRow')
class PostTable extends Table {
  @override
  String get tableName => 'post';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get tags => text().map(const StringListConverter())();
  IntColumn get commentsCount => integer()();
  IntColumn get likesCount => integer().withDefault(const Constant(0))();
  BoolColumn get likedByMe => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CommentRow')
class CommentTable extends Table {
  @override
  String get tableName => 'comment';

  TextColumn get id => text()();
  TextColumn get postId => text()();
  TextColumn get userId => text()();
  TextColumn get body => text()();
  TextColumn get username => text()();
  IntColumn get likesCount => integer().withDefault(const Constant(0))();
  BoolColumn get likedByMe => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('UserRow')
class UserTable extends Table {
  @override
  String get tableName => 'user';

  TextColumn get id => text()();
  TextColumn get username => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get imageUrl => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
