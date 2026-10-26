import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:core/core.dart';
import 'package:ui/ui.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/entities/users.dart';
import '../../../domain/use_cases/observe_users.dart';
import '../../../domain/use_cases/reload_users.dart';
import '../../../navigation_ports.dart';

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
  final OpenUserPosts _openUserPosts;

  factory UsersPageBloc(
    PageHost pageHost, {
    required ObserveUsersUseCase observeUsers,
    required ReloadUsersUseCase reloadUsers,
    required OpenUserPosts openUserPosts,
  }) {
    return UsersPageBloc._(
      const UsersPageBlocState(users: ValueState.empty()),
      pageHost,
      observeUsers,
      reloadUsers,
      openUserPosts,
    );
  }

  UsersPageBloc._(super.initialState, super.pageHost, this._observeUsers, this._reloadUsers, this._openUserPosts) {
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
    await _reloadUsers();
  }

  void openPosts(User user) {
    _openUserPosts.push(userId: user.id);
  }
}
