import 'package:core/core.dart';

extension type const PostId._(String _value) implements Object, StringIdentifier {
  PostId(this._value) {
    validate('post id');
  }

  factory PostId.fromWire(String value) => PostId(value);

  String get toWire => stringValue;
}
