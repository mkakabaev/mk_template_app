import 'logging.dart';

/// Simple elapsed-time logger. Starts on construction; call [stop] once.
class MyStopwatch with LoggerObject {
  final _sw = Stopwatch()..start();

  @override
  String get logName => '⏱️';

  void stop(String label) {
    _sw.stop();
    log('$label: elapsed ${_formatWithGroupSeparators(_sw.elapsedMicroseconds)} µs');
  }

  static final _groupSepRegExp = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
  String _formatWithGroupSeparators(int value) => value.toString().replaceAllMapped(_groupSepRegExp, (m) => '${m[1]},');
}
