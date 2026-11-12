import 'package:equatable/equatable.dart';

import 'comment.dart';

class Comments extends Equatable {
  final List<Comment> items;
  const new({required this.items});

  @override
  List<Object?> get props => [items];
}
