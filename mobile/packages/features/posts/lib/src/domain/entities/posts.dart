import 'package:equatable/equatable.dart';

import 'post.dart';

class Posts extends Equatable {
  final List<Post> items;
  const Posts({required this.items});

  @override
  List<Object?> get props => [items];
}
