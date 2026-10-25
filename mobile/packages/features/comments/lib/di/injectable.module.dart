// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:backend_client/backend_client.dart' as _i18;
import 'package:comments/src/data/repositories/comments_repository_impl.dart'
    as _i340;
import 'package:comments/src/domain/repositories/comments_repository.dart'
    as _i781;
import 'package:comments/src/domain/use_cases/observe_comments_for_post.dart'
    as _i924;
import 'package:comments/src/domain/use_cases/reload_comments_for_post.dart'
    as _i517;
import 'package:comments/src/domain/use_cases/subscribe_to_post_comment_likes.dart'
    as _i716;
import 'package:comments/src/domain/use_cases/toggle_comment_like.dart'
    as _i553;
import 'package:comments/src/domain/use_cases/unsubscribe_from_post_comment_likes.dart'
    as _i801;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_store/local_store.dart' as _i127;
import 'package:users/users.dart' as _i378;

class CommentsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i781.CommentsRepository>(
        () => _i340.CommentsRepositoryImpl(
              gh<_i18.ApiClient>(),
              gh<_i127.LocalStore>(),
              gh<_i18.RealtimeClient>(),
              gh<_i378.ObserveMyUserUseCase>(),
            ));
    gh.factory<_i924.ObserveCommentsForPostUseCase>(() =>
        _i924.ObserveCommentsForPostUseCase(gh<_i781.CommentsRepository>()));
    gh.factory<_i517.ReloadCommentsForPostUseCase>(() =>
        _i517.ReloadCommentsForPostUseCase(gh<_i781.CommentsRepository>()));
    gh.factory<_i716.SubscribeToPostCommentLikesUseCase>(() =>
        _i716.SubscribeToPostCommentLikesUseCase(
            gh<_i781.CommentsRepository>()));
    gh.factory<_i553.ToggleCommentLikeUseCase>(
        () => _i553.ToggleCommentLikeUseCase(gh<_i781.CommentsRepository>()));
    gh.factory<_i801.UnsubscribeFromPostCommentLikesUseCase>(() =>
        _i801.UnsubscribeFromPostCommentLikesUseCase(
            gh<_i781.CommentsRepository>()));
  }
}
