import 'package:comments/comments_ui.dart';
import 'package:posts/posts.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class PostCommentsRiverpodRoute extends AppRoute implements SwitchToPostCommentsRiverpod {
  PostCommentsRiverpodRoute()
    : super(
        name: 'PostCommentsRiverpodRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPageRiverpod(postId: PostId.fromWire(state.pathParameters[_postIdKey]!)),
      );

  @override
  void push({required PostId postId}) => performPush(pathParameters: {_postIdKey: postId.toWire});
}

const _postIdKey = 'postId';
