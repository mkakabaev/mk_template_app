import 'package:backend_client/src/api_client/dtos/dtos.dart';
import 'package:backend_client/src/backend_session.dart';

import 'package:core/core.dart';

/// Stubs [BackendSession.attachRefreshCredentials] for realtime tests.
class RefreshCredentialsStub {
  final refreshTokens = <String>[];
  Result<SignInResponseDto> result = Result.error(AppError('refresh not stubbed'));

  void attach(BackendSession session) {
    session.attachRefreshCredentials((token) async {
      refreshTokens.add(token);
      return result;
    });
  }
}
