//
// Public API for the Auth feature (entities + use cases + navigation ports).
// Pages: auth_ui.dart.
//

export 'src/domain/entities/auth_session.dart';
export 'src/domain/entities/auth_session_gate.dart';
export 'src/domain/entities/credentials_hint.dart';
export 'src/domain/entities/sign_in_request.dart';
export 'src/domain/entities/sign_up_request.dart';
export 'src/domain/use_cases/get_credentials_hint.dart';
export 'src/domain/use_cases/initialize_auth_session.dart';
export 'src/domain/use_cases/observe_auth_session.dart';
export 'src/domain/use_cases/sign_in.dart';
export 'src/domain/use_cases/sign_out.dart';
export 'src/domain/use_cases/sign_up.dart';
export 'src/navigation_ports.dart';
