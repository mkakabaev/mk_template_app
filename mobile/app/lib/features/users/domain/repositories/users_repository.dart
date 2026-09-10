import 'package:core/core.dart';

import '../entities/user.dart';

abstract interface class UsersRepository {
  Future<ValueState<User>> reloadMyUser();
  FutureResult<void> updateMyUser({required User user});
  ValueStream<ValueState<User>> get myUser;
}
