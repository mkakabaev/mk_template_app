import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/use_cases/get_auth_session.dart';
import 'package:app/features/users/data/repositories/users_repository+impl.dart';
import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/entities/user_id.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../../../support/fakes/api_client_fake.dart';

void main() {
  late FakeApiClient api;
  late BehaviorSubject<AuthSession> session;

  setUp(() {
    api = FakeApiClient();
    session = BehaviorSubject<AuthSession>.seeded(const AuthSession.signedIn());
  });

  tearDown(() async {
    await session.close();
    await api.close();
  });

  UsersRepositoryImpl buildRepo() => UsersRepositoryImpl(api, _ScriptedGetAuthSessionUseCase(session));

  User user({String? imageUrl = 'https://cdn/ada.png'}) {
    return User(id: UserId.fromWire(8), username: 'ada', firstName: 'Ada', lastName: 'Lovelace', imageUrl: imageUrl);
  }

  UserDto userDto({String? imageUrl = 'https://cdn/ada.png'}) {
    return UserDto(id: const UserIdDto(8), username: 'ada', firstName: 'Ada', lastName: 'Lovelace', imageUrl: imageUrl);
  }

  test('maps the profile, including a missing image', () async {
    final repo = buildRepo();
    api.getMyUserResult = Result.value(userDto());

    final loaded = await repo.reloadMyUser();

    expect(loaded, ValueState<User>.loaded(user()));
    expect(api.getMyUserCalls, 1);

    api.getMyUserResult = Result.value(userDto(imageUrl: null));
    final withoutImage = await repo.reloadMyUser();

    expect(withoutImage.value?.imageUrl, isNull);
    expect(withoutImage.value?.id, UserId.fromWire(8));
  });

  test('surfaces an API error as a failed load', () async {
    api.getMyUserResult = Result.error(MyError.network('down'));

    final state = await buildRepo().reloadMyUser();

    expect(state, ValueState<User>.loadFailed(MyError.network('down'), null));
  });

  test('updateMyUser writes the entity without calling the API', () async {
    final repo = buildRepo();
    final edited = user(imageUrl: null);

    final result = await repo.updateMyUser(user: edited);

    expect(result.isValue, isTrue);
    expect(repo.myUser.value, ValueState<User>.loaded(edited));
    expect(api.getMyUserCalls, 0);
  });

  test('clears the profile when the session ends', () async {
    final repo = buildRepo();
    api.getMyUserResult = Result.value(userDto());
    await repo.reloadMyUser();

    session.add(const AuthSession.signedOut());
    await pumpEventQueue();

    expect(repo.myUser.value, isA<ValueStateEmpty<User>>());
  });
}

class _ScriptedGetAuthSessionUseCase implements GetAuthSessionUseCase {
  _ScriptedGetAuthSessionUseCase(this.session);

  final Stream<AuthSession> session;

  @override
  Stream<AuthSession> call() => session;
}
