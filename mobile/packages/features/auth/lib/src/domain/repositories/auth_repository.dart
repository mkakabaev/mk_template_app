import 'package:core/core.dart';

import '../entities/auth_session.dart';
import '../entities/auth_session_gate.dart';
import '../entities/credentials_hint.dart';
import '../entities/sign_in_request.dart';
import '../entities/sign_up_request.dart';

abstract interface class AuthRepository {
  ValueStream<AuthSession> get authSession;

  /// One-shot app startup: install establishing gates, then restore credentials
  /// (or emit signedOut). Subsequent signIn() reuses the same gate list.
  Future<void> initialize(List<AuthSessionGate> establishingGates);

  Future<void> signOut();
  FutureResult<void> signIn(SignInRequest request);
  FutureResult<void> signUp(SignUpRequest request);
  FutureResult<CredentialsHint> getCredentialsHint();
}
