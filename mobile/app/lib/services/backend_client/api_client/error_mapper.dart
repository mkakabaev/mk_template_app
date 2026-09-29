import 'package:core/core.dart';

/// Maps backend `code` values shared by REST error bodies and GraphQL error extensions.
MyError errorFromApiCode(String code, String message) => switch (code) {
  'TOKEN_EXPIRED' => MyError(message, type: MyErrorType.tokenExpired),
  'INVALID_CREDENTIALS' => MyError.invalidCredentials(message),
  'NOT_AUTHENTICATED' || 'INVALID_TOKEN' => MyError.unauthorized(message),
  _ => MyError(message),
};
