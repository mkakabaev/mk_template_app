import 'package:app/di/di.dart';

/// Current device tag sent as [headerName]. Settings writes it; HTTP and sockets read it.
@lazySingleton
class ClientDeviceTag {

  static const _headerName = 'X-Device-Tag';
  static const _maxLength = 64;

  static String _normalize(String raw) {
    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      if (rune < 0x20 || rune == 0x7f) {
        continue;
      }
      buffer.writeCharCode(rune);
    }
    final trimmed = buffer.toString().trim();
    final runes = trimmed.runes.toList();
    if (runes.length <= _maxLength) {
      return trimmed;
    }
    return String.fromCharCodes(runes.take(_maxLength));
  }

  String _value = '';

  String get value => _value;

  set value(String value) {
    _value = _normalize(value);
  }

  /// Sets [headerName] on [headers], or removes it when the tag is empty.
  void applyTag(Map<String, dynamic> headers) {
    if (_value.isEmpty) {
      headers.remove(_headerName);
      return;
    }
    headers[_headerName] = _value;
  }
}
