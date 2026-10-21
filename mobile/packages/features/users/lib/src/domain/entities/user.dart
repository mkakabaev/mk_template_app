import 'package:equatable/equatable.dart';

import 'user_id.dart';

class User extends Equatable {
  final UserId id;
  final String firstName;
  final String lastName;
  final String? imageUrl;
  final String username;

  const User({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.id,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, username, firstName, lastName, imageUrl];

  String get fullName => '$firstName $lastName'.trim();
}
