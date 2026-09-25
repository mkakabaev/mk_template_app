import 'package:core/core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:app/di/di.dart';

import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_my_posts.dart';
import '../../../domain/use_cases/reload_my_posts.dart';

part 'provider.g.dart';

@riverpod
class MyPosts extends _$MyPosts {
  @override
  Stream<ValueState<Posts>> build() {
    return getIt<ObserveMyPostsUseCase>()();
  }

  Future<void> reload() async {
    final _ = await getIt<ReloadMyPostsUseCase>()();
  }
}
