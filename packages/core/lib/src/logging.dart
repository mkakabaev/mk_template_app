import 'dart:developer' as developer;

enum LogLevel { all, errors, nothing }

/// A destination for messages produced by [LoggerObject].
abstract interface class LogOutput {
  void write(String message, {Object? error});
}

/// Default output: [developer.log].
final class DeveloperLogOutput implements LogOutput {
  const DeveloperLogOutput();

  @override
  void write(String message, {Object? error, String? name}) {
    developer.log(message, error: error, name: name ?? '');
  }
}

mixin LoggerObject {
  /// Destinations that every [LoggerObject] writes to. Defaults to [DeveloperLogOutput].
  static List<LogOutput> outputs = [const DeveloperLogOutput()];

  LogLevel get logLevel => LogLevel.all;

  String get logName;

  void log(String s, {Object? error}) {
    switch (logLevel) {
      case LogLevel.all:
        break;
      case LogLevel.errors:
        if (error == null) {
          return;
        }
        break;
      case LogLevel.nothing:
        return;
    }

    final buffer = StringBuffer();
    final t = DateTime.now();
    buffer.write('[');
    buffer.write(t.hour.toString().padLeft(2, '0'));
    buffer.write(':');
    buffer.write(t.minute.toString().padLeft(2, '0'));
    buffer.write(':');
    buffer.write(t.second.toString().padLeft(2, '0'));
    buffer.write('.');
    buffer.write(t.millisecond.toString().padLeft(3, '0'));
    buffer.write('] ');
    buffer.write(logName);
    buffer.write(': ');
    buffer.write(s);
    final message = buffer.toString();
    for (final output in LoggerObject.outputs) {
      output.write(message, error: error);
    }
  }
}
