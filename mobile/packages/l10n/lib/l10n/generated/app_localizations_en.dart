// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get deviceTag => 'Device tag';

  @override
  String get deviceTagHelper => 'Shown in server logs so this device is easy to tell apart.';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signOut => 'Sign Out';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get requiredField => 'This field is mandatory';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get demoCredentialsDescription =>
      'The local API seeds demo users on first start. You can try the following credentials:';

  @override
  String get insert => 'Insert';

  @override
  String get reload => 'Reload';

  @override
  String get loading => 'Loading...';

  @override
  String get userProfile => 'User Profile';

  @override
  String get refreshing => 'Refreshing...';

  @override
  String get swipeToRefresh => 'Swipe to refresh the data';

  @override
  String get posts => 'Posts';

  @override
  String get users => 'Users';

  @override
  String get comments => 'Comments';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count comments', one: '$count comment');
    return '$_temp0';
  }

  @override
  String likesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count likes', one: '$count like');
    return '$_temp0';
  }

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get oops => 'Oops!';

  @override
  String unableToOpen(String uri) {
    return 'Unable to open $uri';
  }

  @override
  String get goHome => 'Go home';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorServerBusy => 'The server is busy. Try again later';

  @override
  String get errorNetwork => 'A network error occurred. Please try again.';

  @override
  String get errorUnauthenticated => 'Sign-in required';

  @override
  String get errorForbidden => 'Access denied';

  @override
  String get errorBadRequest => 'Invalid request';

  @override
  String get errorServer => 'Server error';

  @override
  String get errorTokenExpired => 'Session expired';

  @override
  String get errorInvalidCredentials => 'Invalid username or password';

  @override
  String get imageNotFound => 'Image not found';

  @override
  String get imageNotLoaded => 'Couldn\'t load image';
}
