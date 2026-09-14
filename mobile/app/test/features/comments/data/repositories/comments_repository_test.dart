import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/comments/data/repositories/comments_repository+impl.dart';
import 'package:app/features/comments/domain/entities/comment.dart';
import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../../../support/fakes/api_client_fake.dart';

void main() {
  late FakeApiClient api;

  setUp(() => api = FakeApiClient());
  tearDown(() => api.close());

  test('maps comment fields and forwards the post id', () async {
    api.commentsResult = Result.value(
      CommentsDto(
        comments: [CommentDto(id: 4, body: 'Nice', postId: 12, userId: const UserIdDto(9), username: 'ada')],
      ),
    );

    final result = await CommentsRepositoryImpl(api).getCommentsForPost(12);

    expect(api.commentRequests, [12]);
    expect(
      result.requiredValue,
      Comments(
        items: [Comment(id: 4, body: 'Nice', postId: 12, userId: UserId.fromWire(9), username: 'ada')],
      ),
    );
  });

  test('maps an empty list', () async {
    api.commentsResult = Result.value(const CommentsDto());

    final result = await CommentsRepositoryImpl(api).getCommentsForPost(1);

    expect(result.requiredValue, const Comments(items: []));
  });

  test('passes an API error through without mapping', () async {
    api.commentsResult = Result.error(MyError('down'));

    final result = await CommentsRepositoryImpl(api).getCommentsForPost(3);

    expect(result.isError, isTrue);
    expect(result.requiredError, MyError('down'));
  });
}
