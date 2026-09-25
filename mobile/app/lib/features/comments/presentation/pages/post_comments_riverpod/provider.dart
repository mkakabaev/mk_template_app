import 'package:core/core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';

import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/observe_comments_for_post.dart';
import '../../../domain/use_cases/reload_comments_for_post.dart';

part 'provider.g.dart';

@riverpod
class CommentsForPost extends _$CommentsForPost {
  @override
  Stream<ValueState<Comments>> build(PostId postId) {
    return getIt<ObserveCommentsForPostUseCase>()(postId);
  }

  Future<void> reload() async {
    final _ = await getIt<ReloadCommentsForPostUseCase>()(postId);
  }
}
