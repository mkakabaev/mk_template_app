import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_my_posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_my_posts.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';

class PostsPageBlocState extends Equatable {
  final ValueState<Posts> myPosts;
  final String? avatarUrl;

  const PostsPageBlocState({required this.myPosts, this.avatarUrl});

  PostsPageBlocState copyWith({ValueState<Posts>? myPosts}) {
    return PostsPageBlocState(myPosts: myPosts ?? this.myPosts, avatarUrl: avatarUrl);
  }

  @override
  List<Object?> get props => [myPosts, avatarUrl];
}

class PostsPageBloc extends PageBloc<PostsPageBlocState> {
  final UserId? _userId;
  final ObserveMyPostsUseCase _observeMyPosts;
  final ReloadMyPostsUseCase _reloadMyPosts;
  final ObservePostsForUserUseCase _observePostsForUser;
  final ReloadPostsForUserUseCase _reloadPostsForUser;
  final ObserveMyUserUseCase _observeMyUser;
  final ObserveUsersUseCase _observeUsers;

  factory PostsPageBloc(
    PageHost pageHost, {
    UserId? userId,
    required ObserveMyPostsUseCase observeMyPosts,
    required ReloadMyPostsUseCase reloadMyPosts,
    required ObservePostsForUserUseCase observePostsForUser,
    required ReloadPostsForUserUseCase reloadPostsForUser,
    required ObserveMyUserUseCase observeMyUser,
    required ObserveUsersUseCase observeUsers,
  }) {
    final initialState = PostsPageBlocState(myPosts: ValueState.empty());
    return PostsPageBloc._(
      initialState,
      pageHost,
      userId,
      observeMyPosts,
      reloadMyPosts,
      observePostsForUser,
      reloadPostsForUser,
      observeMyUser,
      observeUsers,
    );
  }

  PostsPageBloc._(
    super.initialState,
    super.pageHost,
    this._userId,
    this._observeMyPosts,
    this._reloadMyPosts,
    this._observePostsForUser,
    this._reloadPostsForUser,
    this._observeMyUser,
    this._observeUsers,
  ) {
    final userId = _userId;
    if (userId == null) {
      _bindPosts(_observeMyPosts(), reloadMyPosts);
      _bindAvatar(_observeMyUser().map((userState) => userState.value?.imageUrl));
    } else {
      _bindPosts(_observePostsForUser(userId), reloadMyPosts);
      _bindAvatar(_observeUsers().map((usersState) => _imageUrlFor(usersState.value, userId)));
    }
  }

  Future<void> reloadMyPosts() async {
    pageHost.hideErrors();
    final userId = _userId;
    if (userId == null) {
      final _ = await _reloadMyPosts();
    } else {
      final _ = await _reloadPostsForUser(userId);
    }
  }

  void openComments(Post post) {
    getIt<PostCommentsRoute>().push(postId: post.id);
  }

  void _bindPosts(ValueStream<ValueState<Posts>> postsStream, Future<void> Function() reload) {
    final posts = postsStream.value;
    if (posts.isEmpty || posts.error != null) {
      Future(() => reload());
    }

    disposeBag.subscriptions <<
        postsStream.listen((value) {
          if (value case ValueStateLoadFailed(:final error, value: final postItems) when postItems != null) {
            pageHost.showError(error);
          }

          emit(state.copyWith(myPosts: value));
        });
  }

  void _bindAvatar(Stream<String?> imageUrls) {
    disposeBag.subscriptions <<
        imageUrls.listen((imageUrl) {
          emit(PostsPageBlocState(myPosts: state.myPosts, avatarUrl: imageUrl));
        });
  }

  String? _imageUrlFor(Users? users, UserId userId) {
    if (users == null) {
      return null;
    }
    for (final user in users.items) {
      if (user.id == userId) {
        return user.imageUrl;
      }
    }
    return null;
  }
}
