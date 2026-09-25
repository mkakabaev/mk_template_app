import 'package:equatable/equatable.dart';

enum MyErrorType { other, unauthorized, tokenExpired, invalidCredentials, offline, network }

class MyError extends Error with Equatable {
  final String message;
  final MyErrorType type;

  MyError(this.message, {this.type = MyErrorType.other});

  MyError.unauthorized(this.message) : type = MyErrorType.unauthorized;
  MyError.invalidCredentials(this.message) : type = MyErrorType.invalidCredentials;
  MyError.offline(this.message) : type = MyErrorType.offline;
  MyError.network(this.message) : type = MyErrorType.network;

  factory MyError.from(Object e) {
    if (e is MyError) {
      return e;
    }
    return MyError('$e');
  }

  static MyError? fromOptional(Object? e) {
    if (e == null) {
      return null;
    }
    if (e is MyError) {
      return e;
    }
    return MyError('$e');
  }

  @override
  String toString() {
    return message;
  }

  @override
  List<Object?> get props => [message, type];
}
