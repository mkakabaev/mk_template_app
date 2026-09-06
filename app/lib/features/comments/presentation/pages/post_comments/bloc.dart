import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/get_comments_for_post.dart';

class PostCommentsPageBlocState extends Equatable {
  final ValueState<Comments> comments;
  const PostCommentsPageBlocState({required this.comments});

  PostCommentsPageBlocState copyWith({ValueState<Comments>? comments}) {
    return PostCommentsPageBlocState(comments: comments ?? this.comments);
  }

  @override
  List<Object> get props => [comments];
}

class PostCommentsPageBloc extends PageBloc<PostCommentsPageBlocState> {
  final int postId;

  factory PostCommentsPageBloc(PageHost pageHost, {required int postId}) {
    return PostCommentsPageBloc._(PostCommentsPageBlocState(comments: ValueState.empty()), pageHost, postId);
  }

  PostCommentsPageBloc._(super.initialState, super.pageHost, this.postId) {
    Future(() => reloadComments());
  }

  Future<void> reloadComments() async {
    pageHost.hideErrors();
    emit(state.copyWith(comments: state.comments.startLoading()));
    final result = await getIt<GetCommentsForPostUseCase>()(postId);
    if (isClosed) {
      return;
    }
    final next = state.comments.endLoading(result);
    if (next case ValueStateLoadFailed(:final error, value: final items) when items != null) {
      pageHost.showError(error);
    }
    emit(state.copyWith(comments: next));
  }
}
