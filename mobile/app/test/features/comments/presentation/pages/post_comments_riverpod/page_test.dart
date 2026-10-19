import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/comments/domain/entities/comment.dart';
import 'package:app/features/comments/domain/entities/comment_id.dart';
import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart';
import 'package:app/features/comments/presentation/pages/post_comments_riverpod/page.dart';
import 'package:app/features/comments/presentation/pages/post_comments_riverpod/provider.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:core/core.dart';

import '../../../../../support/fakes/comments_fakes.dart';
import '../../../../../support/fakes/users_fakes.dart';
import '../../../../../support/pump_page.dart';
import '../../../../../support/recording_page_host.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  late RecordingPageHost host;
  late FakeObserveCommentsForPostUseCase observe;
  late FakeReloadCommentsForPostUseCase reload;

  setUp(() async {
    await resetTestGetIt();
    host = RecordingPageHost();
    observe = FakeObserveCommentsForPostUseCase(const ValueState.empty());
    reload = FakeReloadCommentsForPostUseCase();
    final me = BehaviorSubject<ValueState<User>>.seeded(const ValueState.empty(), sync: true);
    getIt
      ..registerSingleton<ObserveCommentsForPostUseCase>(observe)
      ..registerSingleton<ReloadCommentsForPostUseCase>(reload)
      ..registerSingleton<ObserveMyUserUseCase>(FakeObserveMyUserUseCase(me));
    registerIdleCommentLikeUseCases();
    addTearDown(me.close);
  });

  tearDown(resetTestGetIt);

  Comment comment({String body = 'Nice post', String username = 'ada'}) {
    return Comment(
      id: CommentId.fromWire('1'),
      body: body,
      postId: PostId.fromWire('12'),
      userId: UserId.fromWire('3'),
      username: username,
    );
  }

  Future<void> pumpComments(WidgetTester tester, {String postId = '12'}) async {
    await pumpPage(
      tester,
      ProviderScope(
        child: PostCommentsPageRiverpod(host: host, postId: PostId.fromWire(postId)),
      ),
    );
    await tester.pump();
  }

  test('family keeps one provider per post id', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.listen(commentsForPostProvider(PostId.fromWire('1')), (_, _) {});
    container.listen(commentsForPostProvider(PostId.fromWire('2')), (_, _) {});
    container.listen(commentsForPostProvider(PostId.fromWire('1')), (_, _) {});

    expect(observe.postIds, [PostId.fromWire('1'), PostId.fromWire('2')]);
  });

  testWidgets('shows comments for the post', (tester) async {
    observe.subject.add(ValueState.loaded(Comments(items: [comment()])));

    await pumpComments(tester);

    expect(observe.postIds, [PostId.fromWire('12')]);
    expect(find.text('ada'), findsOneWidget);
    expect(find.text('Nice post'), findsOneWidget);
    expect(host.errors, isEmpty);
  });

  testWidgets('reload asks for the same post', (tester) async {
    observe.subject.add(ValueState.loaded(Comments(items: [comment()])));
    await pumpComments(tester);
    // Created inside the test so the awaited future belongs to the test zone.
    reload.result = Future.value(ValueState.loaded(Comments(items: [comment()])));

    final refresh = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).onRefresh();
    await tester.pump();
    await refresh;

    expect(reload.calls, 1);
    expect(reload.postIds, [PostId.fromWire('12')]);
    expect(host.hideErrorCount, 1);
  });

  testWidgets('shows an error popup when a failure keeps the previous comments', (tester) async {
    observe.subject.add(ValueState.loaded(Comments(items: [comment()])));
    await pumpComments(tester);

    observe.subject.add(ValueState.loadFailed(AppError('stale'), Comments(items: [comment()])));
    await tester.pump();

    expect(host.errors.single.message, 'stale');
    expect(find.text('Nice post'), findsOneWidget);
  });

  testWidgets('shows the error page when the first load fails with no comments', (tester) async {
    observe.subject.add(ValueState.loadFailed(AppError('down'), null));

    await pumpComments(tester);

    expect(host.errors, isEmpty);
    expect(find.text('down'), findsOneWidget);
  });
}
