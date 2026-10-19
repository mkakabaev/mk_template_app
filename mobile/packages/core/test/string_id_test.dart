import 'package:test/test.dart';

import 'package:core/core.dart';

extension type const _SampleId._(String _value) implements StringIdentifier {
  _SampleId(this._value) {
    validate('sample id');
  }
}

void main() {
  test('orders by the underlying string', () {
    final ada = StringIdentifier('ada');
    final grace = StringIdentifier('grace');

    expect(ada.compareTo(grace), lessThan(0));
    expect(grace.compareTo(ada), greaterThan(0));
    expect(ada.compareTo(StringIdentifier('ada')), 0);
  });

  test('subtype ids compare without reading stringValue', () {
    expect(_SampleId('a').compareTo(_SampleId('b')), lessThan(0));
  });
}
