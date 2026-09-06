//
// Public API for the Auth feature (entities + use cases). Pages: auth_ui.dart.
//
export 'domain/entities/auth_session.dart'; // includes AuthSessionGate, AuthSessionStep, GateStatus
export 'domain/entities/credentials_hint.dart';
export 'domain/entities/sign_in_request.dart';
export 'domain/entities/sign_up_request.dart';
export 'domain/use_cases/get_auth_session.dart';
export 'domain/use_cases/get_credentials_hint.dart';
export 'domain/use_cases/sign_in_use_case.dart';
export 'domain/use_cases/sign_out_use_case.dart';
export 'domain/use_cases/sign_up_use_case.dart';
export 'domain/use_cases/initialize_auth_session.dart';
