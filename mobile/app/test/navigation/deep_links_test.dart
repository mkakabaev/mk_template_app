import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:core/core.dart';

import '../support/fakes/auth_fakes.dart';
import '../support/fakes/deep_link_fakes.dart';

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

  group('DeepLinks.start', () {
    late BehaviorSubject<AuthSession> sessions;
    late RecordingSignInRoute signIn;
    late RecordingSignUpRoute signUp;
    late FakeDeepLinkSource source;
    late DeepLinks deepLinks;

    setUp(() {
      sessions = BehaviorSubject<AuthSession>.seeded(const AuthSession.signedOut(), sync: true);
      signIn = RecordingSignInRoute();
      signUp = RecordingSignUpRoute();
      source = FakeDeepLinkSource();
      deepLinks = DeepLinks(FakeGetAuthSessionUseCase(sessions), signIn, signUp, source);
    });

    tearDown(() async {
      await sessions.close();
      await source.dispose();
    });

    test('holds initial link until markReady', () async {
      source.initialLink = Uri.parse('mk-app://posts/12/comments');
      await deepLinks.start();

      expect(deepLinks.pending, '/posts/12/comments');
      expect(signIn.goCount, 0);
    });

    test('warm protected link while signed out holds after ready', () async {
      deepLinks.markReady();
      await deepLinks.start();

      source.emit(Uri.parse('mk-app://posts/12/comments'));
      await Future<void>.delayed(Duration.zero);

      expect(deepLinks.pending, '/posts/12/comments');
      expect(signIn.goCount, 0);
    });

    test('warm public link after ready opens sign-in', () async {
      deepLinks.markReady();
      await deepLinks.start();

      source.emit(Uri.parse('mk-app://sign-in'));
      await Future<void>.delayed(Duration.zero);

      expect(signIn.goCount, 1);
    });

    test('skips stream re-emit of the cold-start URI once', () async {
      final controller = StreamController<Uri>.broadcast();
      source = FakeDeepLinkSource(
        initialLink: Uri.parse('mk-app://sign-in'),
        controller: controller,
      );
      deepLinks = DeepLinks(FakeGetAuthSessionUseCase(sessions), signIn, signUp, source);
      deepLinks.markReady();
      await deepLinks.start();
      expect(signIn.goCount, 1);

      controller.add(Uri.parse('mk-app://sign-in'));
      await Future<void>.delayed(Duration.zero);
      expect(signIn.goCount, 1);

      controller.add(Uri.parse('mk-app://sign-in'));
      await Future<void>.delayed(Duration.zero);
      expect(signIn.goCount, 2);
    });
  });
}
