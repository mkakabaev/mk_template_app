import 'package:app/di/di.dart';
import 'package:app/features/comments/comments_ui.dart';

import '../my_route.dart';

@lazySingleton
class PostCommentsRoute extends MyRoute {
  PostCommentsRoute()
    : super(
        name: 'PostCommentsRoute',
        path: ':postId/comments',
        builder: (_, state) => PostCommentsPage(postId: int.parse(state.pathParameters['postId']!)),
      );

  void go({required int postId}) => performGo(pathParameters: {'postId': '$postId'});

  void push({required int postId}) => performPush(pathParameters: {'postId': '$postId'});
}
