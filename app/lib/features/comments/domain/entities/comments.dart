import 'package:equatable/equatable.dart';

import 'comment.dart';

class Comments extends Equatable {
  final List<Comment> items;
  const Comments({required this.items});

  @override
  List<Object?> get props => [items];
}
