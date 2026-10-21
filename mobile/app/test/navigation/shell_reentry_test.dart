import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/navigation/routes/posts_riverpod.dart';
import 'package:auth/auth.dart';
import 'package:posts/posts.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('pushing shell comments from the posts tab opens comments', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedIn('1'));
    await pumpApp(tester);

    await tester.tap(find.text('Sample post'));
    await tester.pumpAndSettle();

    expect(find.text('Comments'), findsOneWidget);
    expect(find.text('Oops!'), findsNothing);
  });

  testWidgets('pushing shell comments from the riverpod posts page opens the bad route page', (tester) async {
    await registerAppTestDependencies(session: const AuthSession.signedIn('1'));
    await pumpApp(tester);

    getIt<PostsRiverpodRoute>().push();
    await tester.pumpAndSettle();

    getIt<PostCommentsRoute>().push(postId: PostId.fromWire('1'));
    await tester.pumpAndSettle();

    expect(find.text('Oops!'), findsOneWidget);
    expect(find.text('Unable to open /posts/1/comments'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
