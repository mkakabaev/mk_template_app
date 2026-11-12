import 'package:core/core.dart';
import 'package:users/users.dart';

class FakeGetMyUserUseCase(final User? user) implements GetMyUserUseCase {
  @override
  User? call() => user;
}

class FakeObserveMyUserUseCase(final ValueStream<ValueState<User>> user) implements ObserveMyUserUseCase {
  @override
  ValueStream<ValueState<User>> call() => user;
}

class FakeReloadMyUserUseCase(var Future<ValueState<User>> result) implements ReloadMyUserUseCase {
  var calls = 0;
  @override
  Future<ValueState<User>> call() {
    calls += 1;
    return result;
  }
}

class FakeObserveUserUseCase(final ValueStream<ValueState<User>> user) implements ObserveUserUseCase {
  @override
  ValueStream<ValueState<User>> call(UserId userId) => user;
}

class FakeObserveUsersUseCase(final ValueStream<ValueState<Users>> users) implements ObserveUsersUseCase {
  @override
  ValueStream<ValueState<Users>> call() => users;
}

class FakeReloadUsersUseCase(var Future<ValueState<Users>> result) implements ReloadUsersUseCase {
  var calls = 0;
  @override
  Future<ValueState<Users>> call() {
    calls += 1;
    return result;
  }
}
