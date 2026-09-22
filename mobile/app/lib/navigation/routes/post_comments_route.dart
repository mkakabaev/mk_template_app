import 'package:app/di/di.dart';
import 'package:app/features/comments/comments_ui.dart';
import 'package:app/features/posts/posts.dart';

import '../my_route.dart';

@lazySingleton
class PostCommentsRoute extends MyRoute {
  PostCommentsRoute()
    : super(
        name: 'PostCommentsRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPage(postId: PostId.fromWire(state.pathParameters[_postIdKey]!)),
      );

  void go({required PostId postId}) => performGo(pathParameters: {_postIdKey: postId.toWire});

  void push({required PostId postId}) => performPush(pathParameters: {_postIdKey: postId.toWire});
}

const _postIdKey = 'postId';
