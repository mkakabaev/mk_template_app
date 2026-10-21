// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:backend_client/backend_client.dart' as _i18;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_store/local_store.dart' as _i127;
import 'package:posts/src/data/repositories/posts_repository_impl.dart'
    as _i1068;
import 'package:posts/src/domain/repositories/posts_repository.dart' as _i885;
import 'package:posts/src/domain/use_cases/observe_posts_for_user.dart'
    as _i649;
import 'package:posts/src/domain/use_cases/reload_posts_for_user.dart' as _i580;
import 'package:posts/src/domain/use_cases/subscribe_to_user_post_likes.dart'
    as _i973;
import 'package:posts/src/domain/use_cases/toggle_post_like.dart' as _i999;
import 'package:posts/src/domain/use_cases/unsubscribe_from_user_post_likes.dart'
    as _i330;
import 'package:users/users.dart' as _i378;

class PostsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i885.PostsRepository>(() => _i1068.PostsRepositoryImpl(
          gh<_i18.ApiClient>(),
          gh<_i127.LocalStore>(),
          gh<_i18.RealtimeClient>(),
          gh<_i378.ObserveMyUserUseCase>(),
        ));
    gh.factory<_i649.ObservePostsForUserUseCase>(
        () => _i649.ObservePostsForUserUseCase(gh<_i885.PostsRepository>()));
    gh.factory<_i580.ReloadPostsForUserUseCase>(
        () => _i580.ReloadPostsForUserUseCase(gh<_i885.PostsRepository>()));
    gh.factory<_i973.SubscribeToUserPostLikesUseCase>(() =>
        _i973.SubscribeToUserPostLikesUseCase(gh<_i885.PostsRepository>()));
    gh.factory<_i999.TogglePostLikeUseCase>(
        () => _i999.TogglePostLikeUseCase(gh<_i885.PostsRepository>()));
    gh.factory<_i330.UnsubscribeFromUserPostLikesUseCase>(() =>
        _i330.UnsubscribeFromUserPostLikesUseCase(gh<_i885.PostsRepository>()));
  }
}
