import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/observe_posts_for_user.dart';
import 'package:app/features/posts/domain/use_cases/reload_posts_for_user.dart';
import 'package:app/features/posts/presentation/pages/posts_riverpod/page.dart';
import 'package:app/features/users/users.dart';
import 'package:app/features/users/users_ui.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../../../support/fakes/posts_fakes.dart';
import '../../../../../support/fakes/users_fakes.dart';
import '../../../../../support/pump_page.dart';
import '../../../../../support/recording_page_host.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  late RecordingPageHost host;
  late BehaviorSubject<ValueState<Posts>> posts;
  late BehaviorSubject<ValueState<User>> observedUser;
  late FakeObservePostsForUserUseCase observe;
  late FakeReloadPostsForUserUseCase reload;

  setUp(() async {
    await resetTestGetIt();
    host = RecordingPageHost();
    posts = BehaviorSubject<ValueState<Posts>>.seeded(const ValueState.empty(), sync: true);
    observedUser = BehaviorSubject<ValueState<User>>.seeded(const ValueState.empty(), sync: true);
    observe = FakeObservePostsForUserUseCase(posts);
    reload = FakeReloadPostsForUserUseCase(Future.value(const ValueState.empty()));
    getIt
      ..registerSingleton<ObservePostsForUserUseCase>(observe)
      ..registerSingleton<ReloadPostsForUserUseCase>(reload)
      ..registerSingleton<GetMyUserUseCase>(
        FakeGetMyUserUseCase(User(id: UserId.fromWire('1'), username: 'ada', firstName: 'Ada', lastName: 'Lovelace')),
      )
      ..registerSingleton<ObserveUserUseCase>(FakeObserveUserUseCase(observedUser));
    registerIdlePostLikeUseCases();
    addTearDown(posts.close);
    addTearDown(observedUser.close);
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

  Future<void> pumpPosts(WidgetTester tester, {UserId? userId}) async {
    await pumpPage(
      tester,
      ProviderScope(
        child: PostsPageRiverpod(host: host, userId: userId),
      ),
    );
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
    expect(reload.lastUserId, UserId.fromWire('1'));
    expect(host.hideErrorCount, 1);
    expect(find.byType(LoadingPlate), findsOneWidget);
  });

  testWidgets('loads posts and the avatar for a passed user id', (tester) async {
    debugNetworkImageHttpClientProvider = _FakeImageHttpClient.new;
    observedUser.add(
      ValueState.loaded(
        User(
          id: UserId.fromWire('9'),
          username: 'grace',
          firstName: 'Grace',
          lastName: 'Hopper',
          imageUrl: 'https://example.com/grace.png',
        ),
      ),
    );
    posts.add(ValueState.loaded(loadedPosts()));

    try {
      await pumpPosts(tester, userId: UserId.fromWire('9'));

      expect(observe.userIds, contains(UserId.fromWire('9')));
      expect(observe.userIds, isNot(contains(UserId.fromWire('1'))));
      expect(tester.widget<UserAvatar>(find.byType(UserAvatar)).imageUrl, 'https://example.com/grace.png');
      expect(find.text('Hello'), findsOneWidget);
      expect(reload.calls, 0);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  });

  testWidgets('shows an error popup when a failure keeps the previous posts', (tester) async {
    posts.add(ValueState.loaded(loadedPosts()));
    await pumpPosts(tester);

    posts.add(ValueState.loadFailed(AppError('stale'), loadedPosts()));
    await tester.pump();

    expect(host.errors.single.message, 'stale');
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('shows the error page when the first load fails with no posts', (tester) async {
    posts.add(ValueState.loadFailed(AppError('down'), null));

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

class _FakeImageHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeImageRequest();

  @override
  // ignore: avoid-dynamic
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeImageRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async => _FakeImageResponse();

  @override
  // ignore: avoid-dynamic
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeImageResponse implements HttpClientResponse {
  static final _bytes = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, //
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, //
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
    0x42, 0x60, 0x82,
  ]);

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState => .notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(
      _bytes,
    ).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  }

  @override
  // ignore: avoid-dynamic
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
