extension type const StringIdentifier._(String _value) implements Object {
  static const _nonExistedID = "<non-existed-id>";

  StringIdentifier(this._value) {
    validate('generic');
  }

  String get stringValue {
    assert(
      _value != _nonExistedID,
      'An attempt to serialize the special non-existent id placeholder. '
      'Should not happen, check the code!',
    );
    return _value;
  }

  String get logRepresentation => "<$_value>";

  int compareTo(StringIdentifier other) => _value.compareTo(other._value);

  @pragma("vm:prefer-inline")
  void validate(String tag) {
    // An attempt to be a little bit more optimized: trim only when necessary
    if (_value.isEmpty || ((_value[0] == ' ') && _value.trim().isEmpty)) {
      throw ArgumentError('Empty $tag identifier is not allowed');
    }
  }
}
