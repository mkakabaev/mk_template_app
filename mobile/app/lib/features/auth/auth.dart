//
// Public API for the Auth feature (entities + use cases). Pages: auth_ui.dart.
//

export 'domain/entities/auth_session.dart'; // includes AuthSessionGate, AuthSessionStep, GateStatus
export 'domain/use_cases/get_auth_session.dart';
export 'domain/use_cases/sign_out_use_case.dart';
export 'domain/use_cases/initialize_auth_session.dart';
