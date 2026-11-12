import 'package:core/core.dart';

extension type const PostId._(String _value) implements StringIdentifier {
  new(this._value) {
    validate('post id');
  }

  factory fromWire(String value) => PostId(value);

  String get toWire => stringValue;
}
