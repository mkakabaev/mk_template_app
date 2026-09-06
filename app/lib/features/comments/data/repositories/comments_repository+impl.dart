import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../domain/entities/comment.dart';
import '../../domain/entities/comments.dart';
import '../../domain/repositories/comments_repository.dart';

@LazySingleton(as: CommentsRepository)
class CommentsRepositoryImpl implements CommentsRepository {
  final ApiClient _apiClient;

  CommentsRepositoryImpl(this._apiClient);

  @override
  FutureResult<Comments> getCommentsForPost(int postId) async {
    final comments = await _apiClient.getPostComments(postId: postId);
    return comments.map((dto) => dto.toComments());
  }
}

extension on CommentDto {
  Comment toComment() => Comment(
    id: id,
    body: body,
    postId: postId,
    userId: UserId.fromWire(userId.value),
    username: username,
  );
}

extension on CommentsDto {
  Comments toComments() => Comments(items: comments.map((e) => e.toComment()).toList());
}
