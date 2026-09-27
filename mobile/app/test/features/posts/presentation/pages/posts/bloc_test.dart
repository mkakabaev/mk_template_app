import 'package:core/core.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/presentation/pages/posts/bloc.dart';
import 'package:app/features/users/users.dart';
import 'package:app/navigation/routes/post_comments.dart';

import '../../../../../support/fakes/posts_fakes.dart';
import '../../../../../support/fakes/users_fakes.dart';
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
    addTearDown(posts.close);
  });

  tearDown(resetTestGetIt);

  PostsPageBloc buildBloc() {
    final myUser = BehaviorSubject<ValueState<User>>.seeded(const ValueState.empty(), sync: true);
    final directory = BehaviorSubject<ValueState<Users>>.seeded(const ValueState.empty(), sync: true);
    addTearDown(myUser.close);
    addTearDown(directory.close);
    final bloc = PostsPageBloc(
      host,
      observeMyPosts: FakeObserveMyPostsUseCase(posts),
      reloadMyPosts: reload,
      observePostsForUser: FakeObservePostsForUserUseCase(posts),
      reloadPostsForUser: FakeReloadPostsForUserUseCase(Future.value(const ValueState.empty())),
      observeMyUser: FakeObserveMyUserUseCase(myUser),
      observeUsers: FakeObserveUsersUseCase(directory),
    );
    addTearDown(() async {
      if (!bloc.isClosed) await bloc.close();
    });
    return bloc;
  }

  /// The bloc reloads with [Future], an event-queue task. Flush it in tests that start empty.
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

  group('stream', () {
    test('reloads when the stream starts empty', () {
      fakeAsync((async) {
        buildBloc();
        async.elapse(const Duration(milliseconds: 1));
        expect(reload.calls, 1);
        expect(host.hideErrorCount, 1);
      });
    });

    test('does not reload when the stream already has a value', () {
      posts.add(ValueState.loaded(loadedPosts()));

      late final PostsPageBloc bloc;
      fakeAsync((async) {
        bloc = buildBloc();
        async.elapse(const Duration(milliseconds: 1));
      });

      expect(reload.calls, 0);
      expect(bloc.state.myPosts.value?.items.single.title, 'Hello');
      expect(host.errors, isEmpty);
    });

    test('emits later stream values', () async {
      final bloc = buildBloc();
      posts.add(ValueState.loaded(loadedPosts()));
      await pumpEventQueue();

      expect(bloc.state.myPosts.value?.items.single.title, 'Hello');
    });

    test('shows an error popup when a failure keeps the previous posts', () async {
      posts.add(ValueState.loaded(loadedPosts()));
      final bloc = buildBloc();

      posts.add(ValueState.loadFailed(MyError('stale'), loadedPosts()));
      await pumpEventQueue();

      expect(host.errors.single.message, 'stale');
      expect(bloc.state.myPosts.value?.items.single.title, 'Hello');
      expect(bloc.state.myPosts.error?.message, 'stale');
    });

    test('does not show a popup when the first load fails with no posts', () {
      fakeAsync((async) {
        posts.add(ValueState.loadFailed(MyError('down'), null));
        final bloc = buildBloc();
        async.elapse(const Duration(milliseconds: 1));

        expect(host.errors, isEmpty);
        expect(bloc.state.myPosts.error?.message, 'down');
        expect(reload.calls, 1);
      });
    });
  });

  test('reloadMyPosts hides errors and asks the use case to reload', () async {
    late final PostsPageBloc bloc;
    fakeAsync((async) {
      bloc = buildBloc();
      async.elapse(const Duration(milliseconds: 1));
    });
    final hideErrorsBefore = host.hideErrorCount;
    reload.calls = 0;

    await bloc.reloadMyPosts();

    expect(host.hideErrorCount, hideErrorsBefore + 1);
    expect(reload.calls, 1);
  });

  test('openComments pushes the post id', () {
    final route = RecordingPostCommentsRoute();
    getIt.registerSingleton<PostCommentsRoute>(route);
    final bloc = buildBloc();

    bloc.openComments(post(id: '12'));

    expect(route.pushes.single.pathParameters, {'postId': '12'});
  });
}
