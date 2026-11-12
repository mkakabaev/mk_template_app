import 'package:core/core.dart';

extension type const UserId._(String _value) implements StringIdentifier {
  new(this._value) {
    validate('user id');
  }

  factory fromWire(String value) => UserId(value);

  String get toWire => stringValue;
}
