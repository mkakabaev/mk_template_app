import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:app/services/local_store/hive/hive_local_store.dart';
import 'package:app/services/local_store/local_store.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> usersBox;
  late Box<dynamic> postsBox;
  late Box<dynamic> commentsBox;
  late HiveLocalStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_local_store_test_');
    Hive.init(tempDir.path);
    usersBox = await Hive.openBox<dynamic>('test_users');
    postsBox = await Hive.openBox<dynamic>('test_posts');
    commentsBox = await Hive.openBox<dynamic>('test_comments');
    store = HiveLocalStore.forTesting(usersBox: usersBox, postsBox: postsBox, commentsBox: commentsBox);
  });

  tearDown(() async {
    await store.close();
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('replace and watch posts for a user', () async {
    const posts = [
      LocalPostDto(id: '1', userId: '9', title: 'A', body: 'B', tags: ['x'], commentsCount: 0),
    ];

    final events = <List<LocalPostDto>>[];
    final sub = store.watchPostsForUser('9').listen(events.add);

    await store.replacePostsForUser('9', posts);
    await pumpEventQueue();

    expect(events, isNotEmpty);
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
