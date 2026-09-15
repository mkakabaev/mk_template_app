import 'package:core/core.dart';

import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/comments/domain/use_cases/get_comments_for_post.dart';

class FakeGetCommentsForPostUseCase implements GetCommentsForPostUseCase {
  FakeGetCommentsForPostUseCase([Result<Comments>? result])
    : result = Future.value(result ?? Result.value(const Comments(items: [])));

  var calls = 0;
  final postIds = <int>[];
  FutureResult<Comments> result;

  @override
  FutureResult<Comments> call(int postId) {
    calls += 1;
    postIds.add(postId);
    return result;
  }
}
