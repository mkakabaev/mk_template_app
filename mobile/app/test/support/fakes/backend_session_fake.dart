import 'package:app/services/backend_client/backend_session.dart';

/// Records [setCredentials] calls for assertions.
class FakeBackendSession extends BackendSession {
  final setCredentialsCalls = <BackendCredentials?>[];

  @override
  void setCredentials(BackendCredentials? credentials) {
    setCredentialsCalls.add(credentials);
    super.setCredentials(credentials);
  }
}
