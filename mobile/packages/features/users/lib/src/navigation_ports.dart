import 'domain/entities/user_id.dart';

abstract interface class OpenUserPosts {
  void push({required UserId userId});
}

abstract interface class OpenSettings {
  void push();
}
