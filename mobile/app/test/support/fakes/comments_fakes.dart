import 'package:core/core.dart';

import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart';

class FakeObserveCommentsForPostUseCase implements ObserveCommentsForPostUseCase {
  FakeObserveCommentsForPostUseCase([ValueState<Comments>? initial])
    : subject = BehaviorSubject<ValueState<Comments>>.seeded(
        initial ?? ValueState.loaded(const Comments(items: [])),
        sync: true,
      );

  final BehaviorSubject<ValueState<Comments>> subject;
  final postIds = <int>[];

  @override
  ValueStream<ValueState<Comments>> call(int postId) {
    postIds.add(postId);
    return subject.stream;
  }
}

class FakeReloadCommentsForPostUseCase implements ReloadCommentsForPostUseCase {
  FakeReloadCommentsForPostUseCase([Future<ValueState<Comments>>? result])
    : result = result ?? Future.value(ValueState.loaded(const Comments(items: [])));

  var calls = 0;
  final postIds = <int>[];
  Future<ValueState<Comments>> result;

  @override
  Future<ValueState<Comments>> call(int postId) {
    calls += 1;
    postIds.add(postId);
    return result;
  }
}
