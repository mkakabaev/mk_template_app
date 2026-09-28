import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/services/local_store/drift/database.dart';
import 'package:app/services/local_store/drift/drift_local_store.dart';
import 'package:app/services/local_store/local_store.dart';

void main() {
  late LocalStoreDatabase db;
  late DriftLocalStore store;

  setUp(() {
    db = LocalStoreDatabase.forTesting(NativeDatabase.memory());
    store = DriftLocalStore(database: db);
  });

  tearDown(() => store.close());

  test('replace and watch posts for a user', () async {
    const posts = [
      LocalPostDto(id: '1', userId: '9', title: 'A', body: 'B', tags: ['x'], commentsCount: 0),
    ];

    final events = <List<LocalPostDto>>[];
    final sub = store.watchPostsForUser('9').listen(events.add);

    await store.replacePostsForUser('9', posts);
    await pumpEventQueue();

    expect(events.last, posts);
    expect(await store.getPostsForUser('9'), posts);

    await sub.cancel();
  });

  test('replace comments and clearUserData removes profile, posts and comments', () async {
    await store.replaceUser(const LocalUserDto(id: '3', username: 'ada', firstName: 'Ada', lastName: 'Lovelace'));
    await store.replacePostsForUser('3', [
      const LocalPostDto(id: '10', userId: '3', title: 't', body: 'b', tags: [], commentsCount: 1),
    ]);
    await store.replaceCommentsForPost('10', [
      const LocalCommentDto(id: '5', postId: '10', userId: '3', body: 'c', username: 'ada'),
    ]);

    expect(await store.getCommentsForPost('10'), hasLength(1));
    expect(await store.getUser('3'), isNotNull);

    await store.clearUserData('3');

    expect(await store.getUser('3'), isNull);
    expect(await store.getPostsForUser('3'), isEmpty);
    expect(await store.getCommentsForPost('10'), isEmpty);
  });

  test('replaceUsers replaces the directory and drops stale rows', () async {
    await store.replaceUser(const LocalUserDto(id: 'old', username: 'old', firstName: 'Old', lastName: 'User'));
    await store.replaceUsers(const [
      LocalUserDto(id: '1', username: 'ada', firstName: 'Ada', lastName: 'Lovelace'),
      LocalUserDto(id: '2', username: 'grace', firstName: 'Grace', lastName: 'Hopper'),
    ]);

    expect((await store.getUsers()).map((user) => user.id).toSet(), {'1', '2'});
    expect(await store.getUser('old'), isNull);
    expect((await store.getUser('1'))?.username, 'ada');
  });
}
