import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:equatable/equatable.dart';

import 'package:app/di/di.dart';
import 'package:app/navigation/routes/user_posts.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/entities/users.dart';
import '../../../domain/use_cases/observe_users.dart';
import '../../../domain/use_cases/reload_users.dart';

@immutable
final class UsersPageBlocState extends Equatable {
  final ValueState<Users> users;
  const UsersPageBlocState({required this.users});

  UsersPageBlocState copyWith({ValueState<Users>? users}) {
    return UsersPageBlocState(users: users ?? this.users);
  }

  @override
  List<Object> get props => [users];
}

class UsersPageBloc extends PageBloc<UsersPageBlocState> {
  final ObserveUsersUseCase _observeUsers;
  final ReloadUsersUseCase _reloadUsers;

  factory UsersPageBloc(
    PageHost pageHost, {
    required ObserveUsersUseCase observeUsers,
    required ReloadUsersUseCase reloadUsers,
  }) {
    return UsersPageBloc._(const UsersPageBlocState(users: ValueState.empty()), pageHost, observeUsers, reloadUsers);
  }

  UsersPageBloc._(super.initialState, super.pageHost, this._observeUsers, this._reloadUsers) {
    final usersStream = _observeUsers();

    final users = usersStream.value;
    if (users.isEmpty || users.error != null) {
      unawaited(reloadUsers());
    }

    disposeBag.subscriptions <<
        usersStream.listen((value) {
          if (value case ValueStateLoadFailed(:final error, value: final users) when users != null) {
            pageHost.showError(error);
          }

          emit(state.copyWith(users: value));
        });
  }

  Future<void> reloadUsers() async {
    pageHost.hideErrors();
    final _ = await _reloadUsers();
  }

  void openPosts(User user) {
    getIt<UserPostsRoute>().push(userId: user.id);
  }
}
