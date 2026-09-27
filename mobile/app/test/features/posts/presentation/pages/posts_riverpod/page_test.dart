import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/observe_my_posts.dart';
import 'package:app/features/posts/domain/use_cases/reload_my_posts.dart';
import 'package:app/features/posts/presentation/pages/posts_riverpod/page.dart';
import 'package:app/features/users/users.dart';
import 'package:app/ui/ui.dart';

import '../../../../../support/fakes/posts_fakes.dart';
import '../../../../../support/pump_page.dart';
import '../../../../../support/recording_page_host.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  late RecordingPageHost host;
  late BehaviorSubject<ValueState<Posts>> posts;
  late FakeReloadMyPostsUseCase reload;

  setUp(() async {
    await resetTestGetIt();
    host = RecordingPageHost();
    posts = BehaviorSubject<ValueState<Posts>>.seeded(const ValueState.empty(), sync: true);
    reload = FakeReloadMyPostsUseCase(Future.value(const ValueState.empty()));
    getIt
      ..registerSingleton<ObserveMyPostsUseCase>(FakeObserveMyPostsUseCase(posts))
      ..registerSingleton<ReloadMyPostsUseCase>(reload);
    addTearDown(posts.close);
  });

  tearDown(resetTestGetIt);

  Post post({String id = '7', String title = 'Hello'}) {
    return Post(
      id: PostId.fromWire(id),
      userId: UserId.fromWire('3'),
      title: title,
      body: 'Body',
      tags: const [],
      commentsCount: 2,
    );
  }

  Posts loadedPosts([Post? item]) => Posts(items: [item ?? post()]);

  Future<void> pumpPosts(WidgetTester tester) async {
    await pumpPage(tester, ProviderScope(child: PostsPageRiverpod(host: host)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('shows posts from the stream', (tester) async {
    posts.add(ValueState.loaded(loadedPosts()));

    await pumpPosts(tester);

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(Icons.mode_comment_outlined), findsOneWidget);
    expect(reload.calls, 0);
    expect(host.errors, isEmpty);
  });

  testWidgets('reloads when the stream starts empty', (tester) async {
    await pumpPosts(tester);

    expect(reload.calls, 1);
    expect(host.hideErrorCount, 1);
    expect(find.byType(MyLoadingWidget), findsOneWidget);
  });

  testWidgets('shows an error popup when a failure keeps the previous posts', (tester) async {
    posts.add(ValueState.loaded(loadedPosts()));
    await pumpPosts(tester);

    posts.add(ValueState.loadFailed(MyError('stale'), loadedPosts()));
    await tester.pump();

    expect(host.errors.single.message, 'stale');
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('shows the error page when the first load fails with no posts', (tester) async {
    posts.add(ValueState.loadFailed(MyError('down'), null));

    await pumpPosts(tester);

    expect(host.errors, isEmpty);
    expect(find.text('down'), findsOneWidget);
    expect(reload.calls, 1);
  });

  testWidgets('openComments pushes the post id', (tester) async {
    final route = RecordingPostCommentsRiverpodRoute();
    getIt.registerSingleton<PostCommentsRiverpodRoute>(route);
    posts.add(ValueState.loaded(loadedPosts(post(id: '12'))));

    await pumpPosts(tester);
    await tester.tap(find.text('Hello'));
    await tester.pump();

    expect(route.pushes.single.pathParameters, {'postId': '12'});
  });
}
