import 'package:backend_client/src/backend_session.dart';

/// Records [setCredentials] calls for assertions.
class FakeBackendSession extends BackendSession {
  final setCredentialsCalls = <BackendCredentials?>[];

  @override
  void setCredentials(BackendCredentials? credentials) {
    setCredentialsCalls.add(credentials);
    super.setCredentials(credentials);
  }
}
