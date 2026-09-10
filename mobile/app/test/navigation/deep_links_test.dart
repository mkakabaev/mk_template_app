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
    const publicPaths = {'/sign-in', '/sign-up'};

    test('only listed auth entry paths are public', () {
      expect(AppDeepLink.isPublic('/sign-in', publicPaths), isTrue);
      expect(AppDeepLink.isPublic('/sign-up', publicPaths), isTrue);
      expect(AppDeepLink.isPublic('/posts', publicPaths), isFalse);
      expect(AppDeepLink.isPublic('/posts/12/comments', publicPaths), isFalse);
      expect(AppDeepLink.isPublic('/user-profile', publicPaths), isFalse);
    });
  });

  group('AppDeepLink.locationsMatch', () {
    test('matches on path when pending has no query', () {
      expect(AppDeepLink.locationsMatch(Uri.parse('/posts/12/comments'), '/posts/12/comments'), isTrue);
      expect(AppDeepLink.locationsMatch(Uri.parse('/posts'), '/posts/12/comments'), isFalse);
    });

    test('requires query match when pending has a query', () {
      expect(AppDeepLink.locationsMatch(Uri.parse('/posts?tab=mine'), '/posts?tab=mine'), isTrue);
      expect(AppDeepLink.locationsMatch(Uri.parse('/posts?tab=other'), '/posts?tab=mine'), isFalse);
      expect(AppDeepLink.locationsMatch(Uri.parse('/posts'), '/posts?tab=mine'), isFalse);
    });
  });

  group('AppDeepLink.pendingIfFresh', () {
    final heldAt = DateTime.utc(2026, 9, 8, 12, 0);

    test('returns location within TTL', () {
      expect(
        AppDeepLink.pendingIfFresh(
          location: '/posts/1/comments',
          heldAt: heldAt,
          now: heldAt.add(const Duration(minutes: 4, seconds: 59)),
        ),
        '/posts/1/comments',
      );
    });

    test('returns null after TTL', () {
      expect(
        AppDeepLink.pendingIfFresh(
          location: '/posts/1/comments',
          heldAt: heldAt,
          now: heldAt.add(const Duration(minutes: 5, microseconds: 1)),
        ),
        isNull,
      );
    });

    test('returns null when hold is incomplete', () {
      expect(
        AppDeepLink.pendingIfFresh(location: null, heldAt: heldAt, now: heldAt),
        isNull,
      );
      expect(
        AppDeepLink.pendingIfFresh(location: '/posts', heldAt: null, now: heldAt),
        isNull,
      );
    });
  });
}
