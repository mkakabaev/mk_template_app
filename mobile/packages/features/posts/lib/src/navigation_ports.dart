import 'package:users/users.dart';

import 'domain/entities/post_id.dart';

abstract interface class OpenPostComments {
  void push({required PostId postId});
}

abstract interface class SwitchToPostCommentsRiverpod {
  void push({required PostId postId});
}

abstract interface class SwitchToPostsRiverpod {
  void push({UserId? userId});
}
