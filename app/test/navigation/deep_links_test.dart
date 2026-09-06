import 'package:flutter_test/flutter_test.dart';

import 'package:app/navigation/deep_links.dart';

void main() {
  group('AppDeepLink.locationFrom', () {
    test('maps host-as-path links onto router locations', () {
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://posts')), '/posts');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://posts/12/comments')), '/posts/12/comments');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://user-profile')), '/user-profile');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://sign-in')), '/sign-in');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://sign-up')), '/sign-up');
    });

    test('accepts a path-only (triple-slash) form', () {
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app:///posts')), '/posts');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app:///posts/12/comments')), '/posts/12/comments');
    });

    test('keeps query parameters and strips a trailing slash', () {
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://posts?tab=mine')), '/posts?tab=mine');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://posts/')), '/posts');
      expect(AppDeepLink.locationFrom(Uri.parse('mk-app://')), '/');
    });

    test('ignores other schemes', () {
      expect(AppDeepLink.locationFrom(Uri.parse('https://example.com/posts')), isNull);
      expect(AppDeepLink.locationFrom(Uri.parse('http://posts')), isNull);
    });
  });

  group('AppDeepLink.isPublic', () {
    test('only sign-in and sign-up are public', () {
      expect(AppDeepLink.isPublic('/sign-in'), isTrue);
      expect(AppDeepLink.isPublic('/sign-up'), isTrue);
      expect(AppDeepLink.isPublic('/posts'), isFalse);
      expect(AppDeepLink.isPublic('/posts/12/comments'), isFalse);
      expect(AppDeepLink.isPublic('/user-profile'), isFalse);
    });
  });
}
