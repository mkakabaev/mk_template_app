import 'package:equatable/equatable.dart';

enum AppErrorType {
  other,
  unauthorized,
  tokenExpired,
  notFound,
  serverBusy,
  forbidden,
  badRequest,
  internalServerError,
  invalidCredentials,
  network,
}

class AppError extends Error with Equatable {
  final String message;
  final AppErrorType type;

  AppError(this.message, {this.type = .other});
  AppError.unauthorized(String message) : this(message, type: .unauthorized);
  AppError.invalidCredentials(String message) : this(message, type: .invalidCredentials);
  AppError.network(String message) : this(message, type: .network);

  factory AppError.from(Object e) {
    if (e is AppError) {
      return e;
    }
    return AppError('$e');
  }

  static AppError? fromOptional(Object? e) {
    if (e == null) {
      return null;
    }
    if (e is AppError) {
      return e;
    }
    return AppError('$e');
  }

  bool isType(AppErrorType type) => this.type == type;

  @override
  String toString() {
    return message;
  }

  @override
  List<Object?> get props => [message, type];
}
