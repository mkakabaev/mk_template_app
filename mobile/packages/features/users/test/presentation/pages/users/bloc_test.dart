import 'package:flutter_test/flutter_test.dart';

import 'package:core/core.dart';
import 'package:ui/testing.dart';
import 'package:users/src/presentation/pages/users/bloc.dart';
import 'package:users/users.dart';

import '../../../support/fakes/users_fakes.dart';

void main() {
  late RecordingPageHost host;
  late BehaviorSubject<ValueState<Users>> users;

  setUp(() {
    host = RecordingPageHost();
    users = BehaviorSubject<ValueState<Users>>.seeded(const ValueState.empty(), sync: true);
    addTearDown(users.close);
  });

  test('openPosts pushes the user id', () {
    final openUserPosts = RecordingOpenUserPosts();
    final bloc = UsersPageBloc(
      host,
      observeUsers: FakeObserveUsersUseCase(users),
      reloadUsers: FakeReloadUsersUseCase(Future.value(const ValueState.empty())),
      openUserPosts: openUserPosts,
    );
    addTearDown(bloc.close);

    bloc.openPosts(
      User(
        id: UserId.fromWire('4'),
        username: 'ada',
        firstName: 'Ada',
        lastName: 'Lovelace',
        imageUrl: 'https://cdn/ada.png',
      ),
    );

    expect(openUserPosts.userIds, [UserId.fromWire('4')]);
  });
}
