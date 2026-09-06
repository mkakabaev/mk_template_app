import 'package:core/core.dart';

import '../entities/auth_session.dart';
import '../entities/credentials_hint.dart';
import '../entities/sign_in_request.dart';
import '../entities/sign_up_request.dart';

abstract interface class AuthRepository {
  Stream<AuthSession> get authSession;

  // One-shot app startup: install establishing gates, then restore credentials
  // (or emit signedOut). Subsequent signIn() reuses the same gate list.
  // Returns the terminal session: signedIn or signedOut.
  Future<AuthSession> initialize(List<AuthSessionGate> establishingGates);

  Future<void> signOut();
  FutureResult<void> signIn(SignInRequest request);
  FutureResult<void> signUp(SignUpRequest request);
  FutureResult<CredentialsHint?> getCredentialsHint();
}
