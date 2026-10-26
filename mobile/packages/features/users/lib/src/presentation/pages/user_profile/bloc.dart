import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/use_cases/observe_my_user.dart';
import '../../../domain/use_cases/reload_my_user.dart';
import '../../../navigation_ports.dart';

@immutable
final class UserProfilePageBlocState extends Equatable {
  final ValueState<User> user;
  const UserProfilePageBlocState({required this.user});

  UserProfilePageBlocState copyWith({ValueState<User>? user}) {
    return UserProfilePageBlocState(user: user ?? this.user);
  }

  @override
  List<Object> get props => [user];
}

class UserProfilePageBloc extends PageBloc<UserProfilePageBlocState> {
  final ObserveMyUserUseCase _observeMyUser;
  final ReloadMyUserUseCase _reloadMyUser;
  final SignOutUseCase _signOut;
  final OpenSettings _openSettings;

  factory UserProfilePageBloc(
    PageHost pageHost, {
    required ObserveMyUserUseCase observeMyUser,
    required ReloadMyUserUseCase reloadMyUser,
    required SignOutUseCase signOut,
    required OpenSettings openSettings,
  }) {
    return UserProfilePageBloc._(
      const UserProfilePageBlocState(user: ValueState.empty()),
      pageHost,
      observeMyUser,
      reloadMyUser,
      signOut,
      openSettings,
    );
  }

  UserProfilePageBloc._(
    super.initialState,
    super.pageHost,
    this._observeMyUser,
    this._reloadMyUser,
    this._signOut,
    this._openSettings,
  ) {
    final myUserStream = _observeMyUser();

    // Initiate data refreshing on page opening - if we have no data or broken data
    final userState = myUserStream.value;
    if (userState.isEmpty || userState.error != null) {
      unawaited(reloadUser()); // We need to wait for the page to be fully opened (initState is called)
    }

    // Listen to the user data stream
    disposeBag.subscriptions <<
        myUserStream.listen((value) {
          // In case we receive an error AFTER successful value fetching then we still will show
          // existing data but also will show an error popup.
          if (value case ValueStateLoadFailed(:final error, value: final user) when user != null) {
            pageHost.showError(error);
          }

          emit(state.copyWith(user: value));
        });
  }

  Future<void> signOut() async {
    await _signOut();
  }

  void openSettings() {
    _openSettings.push();
  }

  Future<void> reloadUser() async {
    pageHost.hideErrors();
    await _reloadMyUser();
  }
}
