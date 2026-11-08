import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:local_store/local_store.dart';
import 'package:local_store/src/hive/hive_adapters.dart';

void main() {
  late Directory tempDir;
  late IsolatedBox<LocalUserDto> usersBox;
  late IsolatedBox<LocalPostsByUser> postsBox;
  late IsolatedBox<LocalCommentsByPost> commentsBox;
  late HiveLocalStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_local_store_test_');
    await IsolatedHive.init(tempDir.path, isolateNameServer: hiveIsolateNameServer);
    registerHiveLocalStoreAdapters();
    usersBox = await IsolatedHive.openBox<LocalUserDto>('test_users');
    postsBox = await IsolatedHive.openBox<LocalPostsByUser>('test_posts');
    commentsBox = await IsolatedHive.openBox<LocalCommentsByPost>('test_comments');
    store = HiveLocalStore.forTesting(usersBox: usersBox, postsBox: postsBox, commentsBox: commentsBox);
  });

  tearDown(() async {
    await store.close();
    await IsolatedHive.close();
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

  test('replace comments for a post', () async {
    await store.replacePostsForUser('3', [
      const LocalPostDto(id: '10', userId: '3', title: 't', body: 'b', tags: [], commentsCount: 1),
    ]);
    await store.replaceCommentsForPost('10', [
      const LocalCommentDto(id: '5', postId: '10', userId: '3', body: 'c', username: 'ada'),
    ]);

    expect(await store.getCommentsForPost('10'), hasLength(1));
  });

  test('clearAll drops every profile, post and comment', () async {
    await store.replaceUser(const LocalUserDto(id: '3', username: 'ada', firstName: 'Ada', lastName: 'Lovelace'));
    await store.replaceUser(const LocalUserDto(id: '9', username: 'grace', firstName: 'Grace', lastName: 'Hopper'));
    await store.replacePostsForUser('3', [
      const LocalPostDto(id: '10', userId: '3', title: 't', body: 'b', tags: [], commentsCount: 0, likedByMe: true),
    ]);
    await store.replacePostsForUser('9', [
      const LocalPostDto(id: '11', userId: '9', title: 'u', body: 'v', tags: [], commentsCount: 1, likedByMe: true),
    ]);
    await store.replaceCommentsForPost('11', [
      const LocalCommentDto(id: '5', postId: '11', userId: '3', body: 'c', username: 'ada', likedByMe: true),
    ]);

    await store.clearAll();

    expect(await store.getUser('3'), isNull);
    expect(await store.getUser('9'), isNull);
    expect(await store.getPostsForUser('3'), isEmpty);
    expect(await store.getPostsForUser('9'), isEmpty);
    expect(await store.getCommentsForPost('11'), isEmpty);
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
