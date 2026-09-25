import 'package:app/di/di.dart';
import 'package:app/features/comments/comments_ui.dart';
import 'package:app/features/posts/posts.dart';

import '../my_route.dart';

@lazySingleton
class PostCommentsRiverpodRoute extends MyRoute {
  PostCommentsRiverpodRoute()
    : super(
        name: 'PostCommentsRiverpodRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPageRiverpod(postId: PostId.fromWire(state.pathParameters[_postIdKey]!)),
      );

  void push({required PostId postId}) => performPush(pathParameters: {_postIdKey: postId.toWire});
}

const _postIdKey = 'postId';
