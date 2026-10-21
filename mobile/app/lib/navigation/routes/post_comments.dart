import 'package:comments/comments_ui.dart';
import 'package:posts/posts.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class PostCommentsRoute extends AppRoute implements OpenPostComments {
  PostCommentsRoute()
    : super(
        name: 'PostCommentsRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPage(postId: PostId.fromWire(state.pathParameters[_postIdKey]!)),
      );

  void go({required PostId postId}) => performGo(pathParameters: {_postIdKey: postId.toWire});

  @override
  void push({required PostId postId}) => performPush(pathParameters: {_postIdKey: postId.toWire});
}

const _postIdKey = 'postId';
