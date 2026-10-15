import 'package:hive_ce/hive_ce.dart';

import 'package:app/services/local_store/dtos/local_comment_dto.dart';
import 'package:app/services/local_store/dtos/local_post_dto.dart';
import 'package:app/services/local_store/dtos/local_user_dto.dart';

@GenerateAdapters([
  AdapterSpec<LocalUserDto>(),
  AdapterSpec<LocalPostDto>(),
  AdapterSpec<LocalCommentDto>(),
  AdapterSpec<LocalPostsByUser>(),
  AdapterSpec<LocalCommentsByPost>(),
])
part 'hive_adapters.g.dart';

/// Box value for posts belonging to one user.
///
/// Hive cannot open a box whose type is a list of a custom type.
class LocalPostsByUser {
  final List<LocalPostDto> posts;

  const LocalPostsByUser(this.posts);
}

/// Box value for comments belonging to one post.
class LocalCommentsByPost {
  final List<LocalCommentDto> comments;

  const LocalCommentsByPost(this.comments);
}
