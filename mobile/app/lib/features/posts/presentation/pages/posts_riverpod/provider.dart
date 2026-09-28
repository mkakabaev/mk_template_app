import 'package:core/core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';

part 'provider.g.dart';

@riverpod
class PostsForUser extends _$PostsForUser {
  @override
  Stream<ValueState<Posts>> build(UserId userId) {
    return getIt<ObservePostsForUserUseCase>()(userId);
  }

  Future<void> reload() async {
    final _ = await getIt<ReloadPostsForUserUseCase>()(userId);
  }
}
