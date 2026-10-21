import 'package:equatable/equatable.dart';

class LocalUserDto extends Equatable {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String? imageUrl;
  final DateTime? updatedAt;

  const LocalUserDto({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.imageUrl,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, username, firstName, lastName, imageUrl, updatedAt];
}
