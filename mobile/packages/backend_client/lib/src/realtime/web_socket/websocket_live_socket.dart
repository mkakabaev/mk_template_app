import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../client_device_tag.dart';
import '../dtos/like_socket_auth_message_dto.dart';

enum WebSocketLiveSocketAuthResult { success, failure, failureAuthRejected }

/// One WebSocket attempt: channel + auth wait + generation, torn down via [dispose].
class WebSocketLiveSocket {
  static const _authCloseCode = 4001;

  /// Server uses this for auth-frame timeout / missing token — reconnect, do not refresh.
  static const _authTimeoutReason = 'NOT_AUTHENTICATED';
  static const _authTimeout = Duration(seconds: 5);

  final int generation;
  final void Function(WebSocketLiveSocket live, bool authRejected) onErrorOrDone;
  final ClientDeviceTag? deviceTag;

  final WebSocketChannel _channel;
  StreamSubscription<Object?>? _messages; // ignore: cancel_subscriptions
  Completer<bool>? _authWait;
  var _ready = false;
  var _disposed = false;

  /// `4001` with a credential failure (or empty reason). Not server auth-wait timeout.
  bool get _isAuthRejectedClose {
    if (_channel.closeCode != _authCloseCode) {
      return false;
    }
    final reason = _channel.closeReason;
    return reason != _authTimeoutReason;
  }

  bool get isReady => _ready;

  WebSocketLiveSocket({
    required this.generation,
    required WebSocketChannel channel,
    required void Function(Map<String, dynamic> map) onData,
    required this.onErrorOrDone,
    required this.deviceTag,
  }) : _channel = channel {
    _authWait = Completer<bool>();
    _messages = _channel.stream.listen(
      (data) {
        final map = _decodeMap(data);
        if (map == null) {
          return;
        }
        if (map['type'] == 'auth.ok') {
          _completeAuth(true);
          return;
        }
        onData(map);
      },
      onError: (_, _) {
        _completeAuth(false);
        _handleErrorOrDone(false);
      },
      onDone: () {
        _completeAuth(false);
        _handleErrorOrDone(_isAuthRejectedClose);
      },
    );
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _ready = false;
    _completeAuth(false);
    final messages = _messages;
    _messages = null;
    _authWait = null;
    await messages?.cancel();
    try {
      await _channel.sink.close();
    } catch (_) {}
  }

  void markReady() {
    _ready = true;
  }

  void _handleErrorOrDone(bool authRejected) {
    _ready = false;
    onErrorOrDone(this, authRejected);
  }

  void send(Map<String, dynamic> message) {
    if (!_ready) {
      return;
    }
    try {
      _channel.sink.add(jsonEncode(message));
    } catch (_) {
      _handleErrorOrDone(false);
    }
  }

  Future<WebSocketLiveSocketAuthResult> authenticate({required String token}) async {
    try {
      await _channel.ready;
    } catch (_) {
      return .failure;
    }
    if (_channel.closeCode != null) {
      return _isAuthRejectedClose ? .failureAuthRejected : .failure;
    }
    return sendAuthAndWait(token: token);
  }

  Future<WebSocketLiveSocketAuthResult> sendAuthAndWait({required String token}) async {
    if (!_sendAuth(token)) {
      return .failure;
    }
    final authed = await _waitAuth(_authTimeout);
    return switch (authed) {
      true => .success,
      false => _isAuthRejectedClose ? .failureAuthRejected : .failure,
    };
  }

  void _completeAuth(bool ok) {
    final wait = _authWait;
    if (wait != null && !wait.isCompleted) {
      wait.complete(ok);
    }
  }

  Map<String, dynamic>? _decodeMap(Object? data) {
    if (data is! String) {
      return null;
    }
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  bool _sendAuth(String token) {
    if (_disposed) {
      return false;
    }

    final pending = _authWait;
    if (pending == null || pending.isCompleted) {
      _authWait = Completer<bool>();
    }

    final message = LikeSocketAuthMessageDto.bearer(token, deviceTag: deviceTag?.value);
    try {
      _channel.sink.add(jsonEncode(message.toJson()));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _waitAuth(Duration timeout) async {
    final wait = _authWait;
    if (wait == null) {
      return false;
    }
    try {
      return await wait.future.timeout(timeout, onTimeout: () => false);
    } finally {
      if (identical(_authWait, wait)) {
        _authWait = null;
      }
    }
  }
}
