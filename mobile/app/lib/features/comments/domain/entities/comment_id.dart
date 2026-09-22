import 'package:core/core.dart';

extension type const CommentId._(String _value) implements Object, StringIdentifier {
  CommentId(this._value) {
    validate('comment id');
  }

  factory CommentId.fromWire(String value) => CommentId(value);

  String get toWire => stringValue;
}
