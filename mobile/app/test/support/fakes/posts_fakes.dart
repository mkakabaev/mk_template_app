import 'package:core/core.dart';

import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/observe_my_posts.dart';
import 'package:app/features/posts/domain/use_cases/reload_my_posts.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/navigation/routes/post_comments.dart';

import '../recording_navigation.dart';

class FakeObserveMyPostsUseCase implements ObserveMyPostsUseCase {
  FakeObserveMyPostsUseCase(this.posts);

  final ValueStream<ValueState<Posts>> posts;

  @override
  ValueStream<ValueState<Posts>> call() => posts;
}

class FakeReloadMyPostsUseCase implements ReloadMyPostsUseCase {
  FakeReloadMyPostsUseCase(this.result);

  var calls = 0;
  Future<ValueState<Posts>> result;

  @override
  Future<ValueState<Posts>> call() {
    calls += 1;
    return result;
  }
}

class RecordingPostCommentsRoute extends PostCommentsRoute with RecordingNavigation {}

class RecordingPostCommentsRiverpodRoute extends PostCommentsRiverpodRoute with RecordingNavigation {}
