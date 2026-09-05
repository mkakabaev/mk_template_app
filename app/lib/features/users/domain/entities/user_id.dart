import 'package:core/core.dart';

extension type const UserId._(String _value) implements Object, StringIdentifier {
  UserId(this._value) {
    validate('user id');
  }

  factory UserId.fromWire(int value) => UserId(value.toString());

  int get toWire => int.parse(stringValue);
}
