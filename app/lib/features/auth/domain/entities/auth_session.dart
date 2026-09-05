import 'package:mk_kit/mk_kit.dart';

enum GateStatus { pending, inProgress, done, failed }

// A gate that contributes to the session establishing process.
// App bootstrap builds the gate list and passes it to InitializeAuthSessionUseCase.
//
// When establishing begins, auth calls work() for every gate in parallel.
// The session advances to signedIn only after all gates complete successfully.
// If any gate fails, the session returns to signedOut.
class AuthSessionGate {
  final String key;
  final String label;

  // Called by auth when establishing begins. Should perform whatever async
  // work the module needs before the session is considered ready.
  // Throw or return an error to signal failure.
  final Future<void> Function() work;

  const AuthSessionGate({
    required this.key,
    required this.label,
    required this.work,
  });
}

// A snapshot of one gate's progress, carried inside AuthSessionEstablishing.
class AuthSessionStep {
  final String key;
  final String label;
  final GateStatus status;

  const AuthSessionStep({
    required this.key,
    required this.label,
    required this.status,
  });
}

sealed class AuthSession with DescriptionProvider {
  const AuthSession();

  const factory AuthSession.initial() = AuthSessionInitial;
  const factory AuthSession.signedOut() = AuthSessionSignedOut;
  const factory AuthSession.establishing(List<AuthSessionStep> steps) = AuthSessionEstablishing;
  const factory AuthSession.signedIn() = AuthSessionSignedIn;

  bool get isSignedIn => false;
  bool get isEstablishing => false;
}

class AuthSessionInitial extends AuthSession {
  const AuthSessionInitial();
}

class AuthSessionSignedOut extends AuthSession {
  const AuthSessionSignedOut();
}

class AuthSessionEstablishing extends AuthSession {
  final List<AuthSessionStep> steps;

  const AuthSessionEstablishing(this.steps);

  @override
  bool get isEstablishing => true;
}

class AuthSessionSignedIn extends AuthSession {
  const AuthSessionSignedIn();

  @override
  bool get isSignedIn => true;
}
