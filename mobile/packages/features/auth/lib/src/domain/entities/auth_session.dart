import 'package:mk_kit/mk_kit.dart';

sealed class const AuthSession() with DescriptionProvider {
  const factory initial() = AuthSessionInitial;
  const factory signedOut() = AuthSessionSignedOut;
  const factory establishing(List<AuthSessionEstablishingStep> steps, String userId) = AuthSessionEstablishing;
  const factory signedIn(String userId) = AuthSessionSignedIn;

  bool get isSignedIn => false;
  bool get isEstablishing => false;

  /// Wire user id while establishing or signed in; otherwise null.
  String? get userId => null;
}

class const AuthSessionInitial() extends AuthSession;

class const AuthSessionSignedOut() extends AuthSession;

enum AuthSessionEstablishingStatus { pending, inProgress, done, failed }

class const AuthSessionEstablishingStep({
  required final String key,
  required final String label,
  required final AuthSessionEstablishingStatus status,
});

class AuthSessionEstablishing extends AuthSession {
  final List<AuthSessionEstablishingStep> steps;

  @override
  final String userId;

  const new(this.steps, this.userId);

  @override
  bool get isEstablishing => true;
}

class AuthSessionSignedIn extends AuthSession {
  @override
  final String userId;

  const new(this.userId);

  @override
  bool get isSignedIn => true;
}
