import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/auth.dart';
import 'package:app/navigation/auth_router_gate.dart';

void main() {
  const publicPaths = {'/sign-in', '/sign-up'};
  const launchPath = '/launch';
  const badRoutePath = '/404';

  AuthRedirectDecision decide({
    required bool uiReady,
    required AuthSession session,
    required String matchedLocation,
    String? pendingLocation,
  }) {
    return resolveRedirect(
      uiReady: uiReady,
      session: session,
      matchedLocation: matchedLocation,
      pendingLocation: pendingLocation,
      publicPaths: publicPaths,
      launchPath: launchPath,
      badRoutePath: badRoutePath,
    );
  }

  group('resolveRedirect', () {
    test('not ready: stays on launch', () {
      expect(
        decide(uiReady: false, session: const AuthSession.signedOut(), matchedLocation: '/launch'),
        isA<AuthRedirectStay>(),
      );
    });

    test('not ready: elsewhere sends to launch', () {
      expect(
        decide(uiReady: false, session: const AuthSession.signedIn(), matchedLocation: '/posts'),
        isA<AuthRedirectToLaunch>(),
      );
    });

    test('establishing: no redirect', () {
      expect(
        decide(
          uiReady: true,
          session: const AuthSession.establishing([]),
          matchedLocation: '/posts',
        ),
        isA<AuthRedirectStay>(),
      );
    });

    test('initial: no redirect', () {
      expect(
        decide(uiReady: true, session: const AuthSession.initial(), matchedLocation: '/launch'),
        isA<AuthRedirectStay>(),
      );
    });

    test('signedIn on sign-in goes to posts', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedIn(), matchedLocation: '/sign-in'),
        isA<AuthRedirectToPosts>(),
      );
    });

    test('signedIn on launch with pending deep link', () {
      final decision = decide(
        uiReady: true,
        session: const AuthSession.signedIn(),
        matchedLocation: '/launch',
        pendingLocation: '/posts/12/comments',
      );
      expect(decision, isA<AuthRedirectToPending>());
      expect((decision as AuthRedirectToPending).location, '/posts/12/comments');
    });

    test('signedIn on posts stays', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedIn(), matchedLocation: '/posts'),
        isA<AuthRedirectStay>(),
      );
    });

    test('signedOut on posts goes to sign-in', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedOut(), matchedLocation: '/posts'),
        isA<AuthRedirectToSignIn>(),
      );
    });

    test('signedOut on 404 stays', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedOut(), matchedLocation: '/404'),
        isA<AuthRedirectStay>(),
      );
    });

    test('signedOut on launch with public pending opens pending', () {
      final decision = decide(
        uiReady: true,
        session: const AuthSession.signedOut(),
        matchedLocation: '/launch',
        pendingLocation: '/sign-up',
      );
      expect(decision, isA<AuthRedirectToPending>());
      expect((decision as AuthRedirectToPending).location, '/sign-up');
    });

    test('signedOut on launch without pending goes to sign-in', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedOut(), matchedLocation: '/launch'),
        isA<AuthRedirectToSignIn>(),
      );
    });

    test('signedOut on sign-in stays', () {
      expect(
        decide(uiReady: true, session: const AuthSession.signedOut(), matchedLocation: '/sign-in'),
        isA<AuthRedirectStay>(),
      );
    });

    test('signedIn on auth entry returns same pending across repeated decisions', () {
      const pending = '/posts/12/comments';
      final first = decide(
        uiReady: true,
        session: const AuthSession.signedIn(),
        matchedLocation: '/sign-in',
        pendingLocation: pending,
      );
      final second = decide(
        uiReady: true,
        session: const AuthSession.signedIn(),
        matchedLocation: '/sign-in',
        pendingLocation: pending,
      );
      expect(first, isA<AuthRedirectToPending>());
      expect(second, isA<AuthRedirectToPending>());
      expect((first as AuthRedirectToPending).location, pending);
      expect((second as AuthRedirectToPending).location, pending);
    });
  });

  group('shouldConsumePendingArrival', () {
    test('consumes when signed-in user has arrived and may stay', () {
      expect(
        shouldConsumePendingArrival(
          decision: const AuthRedirectStay(),
          currentUri: Uri.parse('/posts'),
          pendingLocation: '/posts',
        ),
        isTrue,
      );
    });

    test('does not consume when signed-out user hits the pending protected path', () {
      expect(
        shouldConsumePendingArrival(
          decision: const AuthRedirectToSignIn(),
          currentUri: Uri.parse('/posts'),
          pendingLocation: '/posts',
        ),
        isFalse,
      );
    });

    test('does not consume before arriving at the pending location', () {
      expect(
        shouldConsumePendingArrival(
          decision: const AuthRedirectStay(),
          currentUri: Uri.parse('/sign-in'),
          pendingLocation: '/posts',
        ),
        isFalse,
      );
    });
  });
}
