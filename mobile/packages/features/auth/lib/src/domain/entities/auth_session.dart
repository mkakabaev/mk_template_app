import 'package:mk_kit/mk_kit.dart';

sealed class AuthSession with DescriptionProvider {
  const AuthSession();

  const factory AuthSession.initial() = AuthSessionInitial;
  const factory AuthSession.signedOut() = AuthSessionSignedOut;
  const factory AuthSession.establishing(List<AuthSessionEstablishingStep> steps, String userId) =
      AuthSessionEstablishing;
  const factory AuthSession.signedIn(String userId) = AuthSessionSignedIn;

  bool get isSignedIn => false;
  bool get isEstablishing => false;

  /// Wire user id while establishing or signed in; otherwise null.
  String? get userId => null;
}

class AuthSessionInitial extends AuthSession {
  const AuthSessionInitial();
}

class AuthSessionSignedOut extends AuthSession {
  const AuthSessionSignedOut();
}

enum AuthSessionEstablishingStatus { pending, inProgress, done, failed }

class AuthSessionEstablishingStep {
  final String key;
  final String label;
  final AuthSessionEstablishingStatus status;

  const AuthSessionEstablishingStep({required this.key, required this.label, required this.status});
}

class AuthSessionEstablishing extends AuthSession {
  final List<AuthSessionEstablishingStep> steps;

  @override
  final String userId;

  const AuthSessionEstablishing(this.steps, this.userId);

  @override
  bool get isEstablishing => true;
}

class AuthSessionSignedIn extends AuthSession {
  @override
  final String userId;

  const AuthSessionSignedIn(this.userId);

  @override
  bool get isSignedIn => true;
}
