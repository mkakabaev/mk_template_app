import 'package:equatable/equatable.dart';

import 'post.dart';

class const Posts({required final List<Post> items}) extends Equatable {
  @override
  List<Object?> get props => [items];
}
