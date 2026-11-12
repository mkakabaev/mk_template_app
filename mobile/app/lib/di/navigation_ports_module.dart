import 'package:injectable/injectable.dart';

import 'package:app/navigation/routes/comments_riverpod.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/navigation/routes/posts_riverpod.dart';
import 'package:app/navigation/routes/settings.dart';
import 'package:app/navigation/routes/settings_riverpod.dart';
import 'package:app/navigation/routes/sign_in.dart';
import 'package:app/navigation/routes/sign_in_riverpod.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:app/navigation/routes/user_posts.dart';
import 'package:auth/auth.dart';
import 'package:comments/comments.dart';
import 'package:posts/posts.dart';
import 'package:settings/settings.dart';
import 'package:users/users.dart';

@module
abstract class NavigationPortsModule() {
  @lazySingleton
  OpenSignIn openSignIn(SignInRoute route) => route;

  @lazySingleton
  OpenSignUp openSignUp(SignUpRoute route) => route;

  @lazySingleton
  SwitchToSignInRiverpod switchToSignInRiverpod(SignInRiverpodRoute route) => route;

  @lazySingleton
  OpenSettings openSettings(SettingsRoute route) => route;

  @lazySingleton
  SwitchToSettingsRiverpod switchToSettingsRiverpod(SettingsRiverpodRoute route) => route;

  @lazySingleton
  OpenUserPosts openUserPosts(UserPostsRoute route) => route;

  @lazySingleton
  OpenPostComments openPostComments(PostCommentsRoute route) => route;

  // Same route instance for both ports — intentional (see CommentsRiverpodRoute).
  @lazySingleton
  OpenPostCommentsRiverpod openPostCommentsRiverpod(CommentsRiverpodRoute route) => route;

  @lazySingleton
  SwitchToCommentsRiverpod switchToCommentsRiverpod(CommentsRiverpodRoute route) => route;

  @lazySingleton
  SwitchToPostsRiverpod switchToPostsRiverpod(PostsRiverpodRoute route) => route;
}
