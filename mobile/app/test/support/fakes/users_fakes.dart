import 'package:core/core.dart';

import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/use_cases/observe_my_user.dart';
import 'package:app/features/users/domain/use_cases/reload_my_user.dart';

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
