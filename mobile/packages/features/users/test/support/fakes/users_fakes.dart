import 'package:users/users.dart';

import 'package:core/core.dart';

class FakeGetMyUserUseCase implements GetMyUserUseCase {
  final User? user;

  FakeGetMyUserUseCase(this.user);

  @override
  User? call() => user;
}

class FakeObserveMyUserUseCase implements ObserveMyUserUseCase {
  FakeObserveMyUserUseCase(this.user);

  final ValueStream<ValueState<User>> user;

  @override
  ValueStream<ValueState<User>> call() => user;
}

class FakeReloadMyUserUseCase implements ReloadMyUserUseCase {
  FakeReloadMyUserUseCase(this.result);

  var calls = 0;
  Future<ValueState<User>> result;

  @override
  Future<ValueState<User>> call() {
    calls += 1;
    return result;
  }
}

class FakeObserveUserUseCase implements ObserveUserUseCase {
  FakeObserveUserUseCase(this.user);

  final ValueStream<ValueState<User>> user;

  @override
  ValueStream<ValueState<User>> call(UserId userId) => user;
}

class FakeObserveUsersUseCase implements ObserveUsersUseCase {
  FakeObserveUsersUseCase(this.users);

  final ValueStream<ValueState<Users>> users;

  @override
  ValueStream<ValueState<Users>> call() => users;
}

class FakeReloadUsersUseCase implements ReloadUsersUseCase {
  FakeReloadUsersUseCase(this.result);

  var calls = 0;
  Future<ValueState<Users>> result;

  @override
  Future<ValueState<Users>> call() {
    calls += 1;
    return result;
  }
}

class RecordingOpenUserPosts implements OpenUserPosts {
  final userIds = <UserId>[];

  @override
  void push({required UserId userId}) {
    userIds.add(userId);
  }
}
