import 'package:core/core.dart';

import '../entities/user.dart';
import '../entities/user_id.dart';
import '../entities/users.dart';

abstract interface class UsersRepository {
  Future<ValueState<User>> reloadMyUser();
  FutureResult<void> updateMyUser({required User user});
  ValueStream<ValueState<User>> get myUser;

  Future<ValueState<Users>> reloadUsers();
  ValueStream<ValueState<Users>> get users;
  ValueStream<ValueState<User>> user(UserId userId);
}
