import 'package:equatable/equatable.dart';

enum AppErrorType {
  other,
  invalidCredentials,
  unauthenticated,
  tokenExpired,
  forbidden,
  notFound,
  serverBusy,
  badRequest,
  internalApp,
  internalServer,
  network,
  networkTimedOut,
}

enum AppErrorStackTraceMergeStrategy { betterOriginal, betterNew }

class AppError with Equatable implements Exception {
  final String message;
  final AppErrorType type;
  final StackTrace? stackTrace; // excluded from equality checks

  new(this.message, {this.type = .other, this.stackTrace});

  new unauthenticated([String message = 'Unauthenticated']) : this(message, type: .unauthenticated);

  new internalAppError(String message) : this(message, type: .internalApp);

  new network(String message) : this(message, type: .network);

  factory from(
    Object e, {
    StackTrace? stackTrace,
    AppErrorStackTraceMergeStrategy stackMergeStrategy = .betterOriginal,
  }) {
    switch (e) {
      case AppError():
        return e.withStackTrace(stackTrace, strategy: stackMergeStrategy);
      case Error(:final stackTrace):
        return AppError(Error.safeToString(e), stackTrace: stackTrace);
      default:
        return AppError(Error.safeToString(e), stackTrace: stackTrace);
    }
  }

  AppError withStackTrace(StackTrace? stackTrace, {AppErrorStackTraceMergeStrategy strategy = .betterOriginal}) {
    switch (strategy) {
      case .betterOriginal:
        if (this.stackTrace != null || stackTrace == null) {
          return this;
        }
        return AppError(message, type: type, stackTrace: stackTrace);
      case .betterNew:
        if (stackTrace == null) {
          return this;
        }
        return AppError(message, type: type, stackTrace: stackTrace);
    }
  }

  bool isType(AppErrorType type) => this.type == type;

  @override
  String toString() => message;

  @override
  List<Object?> get props => [message, type, stackTrace];
}
