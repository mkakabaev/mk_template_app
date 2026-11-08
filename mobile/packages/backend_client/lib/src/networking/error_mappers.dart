import 'package:core/core.dart';

AppError? fromHttpResponse({required int? statusCode, String? message}) {
  if (statusCode != null) {
    switch (statusCode) {
      case 404:
        return AppError(message ?? 'Not found.', type: .notFound);
      case 429:
        return AppError(message ?? 'Server busy. Try again later.', type: .serverBusy);
      case 401:
        return AppError(message ?? 'Unauthenticated.', type: .unauthenticated);
      case 403:
        return AppError(message ?? 'Forbidden.', type: .forbidden);
      case 400:
        return AppError(message ?? 'Bad request.', type: .badRequest);
      case >= 500 && < 600:
        return AppError(message ?? 'Internal server error.', type: .internalServer);
    }
  }
  return null;
}

AppError fromApiCode(String code, String message) => switch (code) {
  'TOKEN_EXPIRED' => .new(message, type: .tokenExpired),
  'INVALID_CREDENTIALS' => .new(message, type: .invalidCredentials),
  'UNAUTHENTICATED' || 'INVALID_TOKEN' => .unauthenticated(message),
  _ => .new(message),
};
