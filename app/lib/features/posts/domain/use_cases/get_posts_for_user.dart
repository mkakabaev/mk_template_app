// import 'package:core/core.dart';
// import 'package:app/di/di.dart';

// import '../entities/posts.dart';
// import '../repositories/posts_repository.dart';

// @injectable
// class GetMyPostsUseCase {
//   final PostsRepository _repository;

//   const GetMyPostsUseCase(this._repository);

//   ValueStream<ValueState<Posts>> call() {
//     final result = _repository.myPosts;
//     if (result.value is ValueStateEmpty) {
//       final _ = _repository.reloadMyPosts();
//     }
//     return result;
//   }
// }
