import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/entities/user_id.dart';
import 'package:app/features/users/domain/entities/users.dart';
import 'package:app/features/users/presentation/pages/users/bloc.dart';
import 'package:app/navigation/routes/user_posts.dart';

import '../../../../../support/fakes/users_fakes.dart';
import '../../../../../support/recording_navigation.dart';
import '../../../../../support/recording_page_host.dart';
import '../../../../../support/test_get_it.dart';

class _RecordingUserPostsRoute extends UserPostsRoute with RecordingNavigation {}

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
    final route = _RecordingUserPostsRoute();
    getIt.registerSingleton<UserPostsRoute>(route);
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

    expect(route.pushes.single.pathParameters, {'userId': '4'});
  });
}
