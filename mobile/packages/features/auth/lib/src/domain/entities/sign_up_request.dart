import 'package:equatable/equatable.dart';

class SignUpRequest extends Equatable {
  final String username;
  final String password;

  const SignUpRequest({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}
