import 'package:core/core.dart';

import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/get_my_posts.dart';
import 'package:app/features/posts/domain/use_cases/reload_my_posts.dart';
import 'package:app/navigation/routes/post_comments_route.dart';

import '../recording_navigation.dart';

class FakeGetMyPostsUseCase implements GetMyPostsUseCase {
  FakeGetMyPostsUseCase(this.posts);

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
