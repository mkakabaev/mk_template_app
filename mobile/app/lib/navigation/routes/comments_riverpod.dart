import 'package:app/di/di.dart';
import 'package:comments/comments.dart';
import 'package:comments/comments_ui.dart';
import 'package:posts/posts.dart';

import '../route.dart';

/// One route, two ports: [OpenPostCommentsRiverpod] (riverpod posts) and
/// [SwitchToCommentsRiverpod] (BLoC comments). Intentional — see navigation docs.
@lazySingleton
class CommentsRiverpodRoute extends AppRoute implements SwitchToCommentsRiverpod, OpenPostCommentsRiverpod {
  CommentsRiverpodRoute()
    : super(
        name: 'PostCommentsRiverpodRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPageRiverpod(postId: PostId.fromWire(state.pathParameters[_postIdKey]!)),
      );

  @override
  void push({required PostId postId}) => performPush(pathParameters: {_postIdKey: postId.toWire});
}

const _postIdKey = 'postId';
