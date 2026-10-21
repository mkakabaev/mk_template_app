import 'package:flutter_test/flutter_test.dart';
import 'package:users/di.dart';
import 'package:users/src/presentation/pages/users/bloc.dart';
import 'package:users/users.dart';

import 'package:core/core.dart';

import '../../../support/fakes/users_fakes.dart';
import '../../../support/recording_page_host.dart';
import '../../../support/test_get_it.dart';

void main() {
  late RecordingPageHost host;
  late BehaviorSubject<ValueState<Users>> users;

  setUp(() async {
    await resetTestGetIt();
    host = RecordingPageHost();
    users = BehaviorSubject<ValueState<Users>>.seeded(const ValueState.empty(), sync: true);
    addTearDown(users.close);
  });

  tearDown(resetTestGetIt);

  test('openPosts pushes the user id', () {
    final openUserPosts = RecordingOpenUserPosts();
    getIt.registerSingleton<OpenUserPosts>(openUserPosts);
    final bloc = UsersPageBloc(
      host,
      observeUsers: FakeObserveUsersUseCase(users),
      reloadUsers: FakeReloadUsersUseCase(Future.value(const ValueState.empty())),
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
