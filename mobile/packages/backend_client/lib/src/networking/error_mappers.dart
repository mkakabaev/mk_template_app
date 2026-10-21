import 'package:core/core.dart';

AppError? fromHttpResponse({required int? statusCode, String? message}) {
  if (statusCode != null) {
    switch (statusCode) {
      case 404:
        return AppError(message ?? 'Not found', type: .notFound);
      case 429:
        return AppError(message ?? 'Server busy. Try again later', type: .serverBusy);
      case 401:
        return AppError(message ?? 'Unauthorized', type: .unauthorized);
      case 403:
        return AppError(message ?? 'Forbidden', type: .forbidden);
      case 400:
        return AppError(message ?? 'Bad Request', type: .badRequest);
      case >= 500 && < 600:
        return AppError(message ?? 'Internal Server Error', type: .internalServerError);
    }
  }
  return null;
}

AppError fromApiCode(String code, String message) => switch (code) {
  'TOKEN_EXPIRED' => AppError(message, type: .tokenExpired),
  'INVALID_CREDENTIALS' => AppError.invalidCredentials(message),
  'NOT_AUTHENTICATED' || 'INVALID_TOKEN' => AppError.unauthorized(message),
  _ => AppError(message),
};
