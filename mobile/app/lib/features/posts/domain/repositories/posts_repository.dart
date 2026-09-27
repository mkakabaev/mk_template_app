import 'package:core/core.dart';

import 'package:app/features/users/users.dart';

import '../entities/posts.dart';

abstract interface class PostsRepository {
  ValueStream<ValueState<Posts>> get myPosts;
  Future<ValueState<Posts>> reloadMyPosts();

  ValueStream<ValueState<Posts>> postsForUser(UserId userId);
  Future<ValueState<Posts>> reloadPostsForUser(UserId userId);
}
