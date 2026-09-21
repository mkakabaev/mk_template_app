import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/routes/post_comments_route.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_my_posts.dart';
import '../../../domain/use_cases/reload_my_posts.dart';

class PostsPageBlocState extends Equatable {
  final ValueState<Posts> myPosts;
  const PostsPageBlocState({required this.myPosts});

  PostsPageBlocState copyWith({ValueState<Posts>? myPosts}) {
    return PostsPageBlocState(myPosts: myPosts ?? this.myPosts);
  }

  @override
  List<Object> get props => [myPosts];
}

class PostsPageBloc extends PageBloc<PostsPageBlocState> {
  final ObserveMyPostsUseCase _observeMyPosts;
  final ReloadMyPostsUseCase _reloadMyPosts;

  factory PostsPageBloc(
    PageHost pageHost, {
    required ObserveMyPostsUseCase observeMyPosts,
    required ReloadMyPostsUseCase reloadMyPosts,
  }) {
    final initialState = PostsPageBlocState(myPosts: ValueState.empty());
    return PostsPageBloc._(initialState, pageHost, observeMyPosts, reloadMyPosts);
  }

  PostsPageBloc._(super.initialState, super.pageHost, this._observeMyPosts, this._reloadMyPosts) {
    final myPostsStream = _observeMyPosts();

    // Initiate data refreshing on page opening - if we have no data or broken data
    final posts = myPostsStream.value;
    if (posts.isEmpty || posts.error != null) {
      Future(() => reloadMyPosts()); // We need to wait for the page to be fully opened (initState is called)
    }

    disposeBag.subscriptions <<
        myPostsStream.listen((value) {
          // In case we receive an error AFTER successful value fetching then we still will show
          // existing data but also will show an error popup.
          if (value case ValueStateLoadFailed(:final error, value: final postItems) when postItems != null) {
            pageHost.showError(error);
          }

          emit(state.copyWith(myPosts: value));
        });
  }

  Future<void> reloadMyPosts() async {
    pageHost.hideErrors();
    final _ = await _reloadMyPosts();
  }

  void openComments(Post post) {
    getIt<PostCommentsRoute>().push(postId: post.id);
  }
}
