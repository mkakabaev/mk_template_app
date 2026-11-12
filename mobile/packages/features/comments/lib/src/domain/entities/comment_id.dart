import 'package:core/core.dart';

extension type const CommentId._(String _value) implements StringIdentifier {
  new(this._value) {
    validate('comment id');
  }

  factory fromWire(String value) => CommentId(value);

  String get toWire => stringValue;
}
