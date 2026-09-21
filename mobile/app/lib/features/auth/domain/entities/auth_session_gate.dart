// A gate that contributes to the session establishing process.
// App bootstrap builds the gate list and passes it to InitializeAuthSessionUseCase.
//
// When establishing begins, auth calls work() for every gate in parallel.
// The session advances to signedIn only after all gates complete successfully.
// If any gate fails, the session returns to signedOut.
final class AuthSessionGate {
  final String key;
  final String label;

  // Called by auth when establishing begins. Should perform whatever async
  // work the module needs before the session is considered ready.
  // Throw or return an error to signal failure.
  final Future<void> Function() work;

  const AuthSessionGate({required this.key, required this.label, required this.work});
}
