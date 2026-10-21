import 'package:equatable/equatable.dart';

import 'user.dart';

class Users extends Equatable {
  final List<User> items;
  const Users({required this.items});

  @override
  List<Object?> get props => [items];
}
