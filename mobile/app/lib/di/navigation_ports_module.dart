import 'package:auth/auth.dart';
import 'package:posts/posts.dart';
import 'package:settings/settings.dart';
import 'package:users/users.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/navigation/routes/post_comments_riverpod.dart';
import 'package:app/navigation/routes/posts_riverpod.dart';
import 'package:app/navigation/routes/settings.dart';
import 'package:app/navigation/routes/settings_riverpod.dart';
import 'package:app/navigation/routes/sign_in.dart';
import 'package:app/navigation/routes/sign_in_riverpod.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:app/navigation/routes/user_posts.dart';

@module
abstract class NavigationPortsModule {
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

  @lazySingleton
  SwitchToPostCommentsRiverpod switchToPostCommentsRiverpod(PostCommentsRiverpodRoute route) => route;

  @lazySingleton
  SwitchToPostsRiverpod switchToPostsRiverpod(PostsRiverpodRoute route) => route;
}
