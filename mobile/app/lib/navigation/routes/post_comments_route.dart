import 'package:app/di/di.dart';
import 'package:app/features/comments/comments_ui.dart';

import '../my_route.dart';

@lazySingleton
class PostCommentsRoute extends MyRoute {
  PostCommentsRoute()
    : super(
        name: 'PostCommentsRoute',
        path: ':$_postIdKey/comments',
        builder: (_, state) => PostCommentsPage(postId: int.parse(state.pathParameters[_postIdKey]!)),
      );

  void go({required int postId}) => performGo(pathParameters: {_postIdKey: '$postId'});

  void push({required int postId}) => performPush(pathParameters: {_postIdKey: '$postId'});
}

const _postIdKey = 'postId';
