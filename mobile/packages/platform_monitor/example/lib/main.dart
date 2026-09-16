import 'dart:async';

import 'package:flutter/material.dart';
import 'package:platform_monitor/platform_monitor.dart';

void main() {
  runApp(const PlatformMonitorExample());
}

class PlatformMonitorExample extends StatefulWidget {
  const PlatformMonitorExample({super.key});

  @override
  State<PlatformMonitorExample> createState() => _PlatformMonitorExampleState();
}

class _PlatformMonitorExampleState extends State<PlatformMonitorExample> {
  final PlatformMonitor _monitor = PlatformMonitor();
  final TextEditingController _messageController = TextEditingController(
    text: 'Hello from Dart',
  );

  StreamSubscription<PlatformSnapshot>? _snapshotSubscription;
  StreamSubscription<NativeMessage>? _messageSubscription;
  PlatformSnapshot? _polledSnapshot;
  PlatformSnapshot? _streamedSnapshot;
  NativeMessage? _nativeMessage;
  Duration _interval = const Duration(seconds: 1);
  String? _error;

  @override
  void initState() {
    super.initState();
    _messageSubscription = _monitor.nativeMessages.listen((message) {
      setState(() {
        _nativeMessage = message;
        _error = null;
      });
    });
    unawaited(_pollSnapshot());
  }

  @override
  void dispose() {
    unawaited(_snapshotSubscription?.cancel());
    unawaited(_messageSubscription?.cancel());
    unawaited(_monitor.dispose());
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pollSnapshot() async {
    try {
      final snapshot = await _monitor.getSnapshot();
      if (!mounted) return;
      setState(() {
        _polledSnapshot = snapshot;
        _error = null;
      });
    } on Object catch (error) {
      _showError(error);
    }
  }

  Future<void> _toggleStream() async {
    if (_snapshotSubscription != null) {
      await _snapshotSubscription?.cancel();
      if (!mounted) return;
      setState(() => _snapshotSubscription = null);
      return;
    }

    final subscription = _monitor.snapshots.listen((snapshot) {
      setState(() {
        _streamedSnapshot = snapshot;
        _error = null;
      });
    }, onError: _showError);
    setState(() => _snapshotSubscription = subscription);
  }

  Future<void> _changeInterval(Duration? interval) async {
    if (interval == null) return;
    try {
      await _monitor.setSamplingInterval(interval);
      if (!mounted) return;
      setState(() {
        _interval = interval;
        _error = null;
      });
    } on Object catch (error) {
      _showError(error);
    }
  }

  Future<void> _requestCallback() async {
    try {
      await _monitor.requestNativeCallback(_messageController.text);
    } on Object catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    setState(() => _error = error.toString());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Pigeon Platform Monitor')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Section(
              title: '@HostApi — Dart triggers native',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: _pollSnapshot,
                    child: const Text('Poll one snapshot'),
                  ),
                  _SnapshotView(snapshot: _polledSnapshot),
                ],
              ),
            ),
            _Section(
              title: '@FlutterApi — native triggers Dart',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      labelText: 'Message sent to native',
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: _requestCallback,
                    child: const Text('Request native callback'),
                  ),
                  Text(
                    _nativeMessage == null
                        ? 'No callback yet'
                        : _nativeMessage!.nativeReply,
                  ),
                ],
              ),
            ),
            _Section(
              title: '@EventChannelApi — native streams to Dart',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<Duration>(
                    initialValue: _interval,
                    decoration: const InputDecoration(labelText: 'Interval'),
                    items: const [
                      DropdownMenuItem(
                        value: Duration(milliseconds: 500),
                        child: Text('500 ms'),
                      ),
                      DropdownMenuItem(
                        value: Duration(seconds: 1),
                        child: Text('1 second'),
                      ),
                      DropdownMenuItem(
                        value: Duration(seconds: 2),
                        child: Text('2 seconds'),
                      ),
                    ],
                    onChanged: _changeInterval,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: _toggleStream,
                    child: Text(
                      _snapshotSubscription == null
                          ? 'Subscribe'
                          : 'Unsubscribe',
                    ),
                  ),
                  _SnapshotView(snapshot: _streamedSnapshot),
                ],
              ),
            ),
            if (_error case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SnapshotView extends StatelessWidget {
  const _SnapshotView({required this.snapshot});

  final PlatformSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final value = snapshot;
    if (value == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text('No snapshot yet'),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        '${value.platform.name} ${value.osVersion}\n'
        '${value.deviceModel}\n'
        'uptime: ${value.uptimeMillis} ms\n'
        'battery: ${value.batteryLevelPercent?.toString() ?? 'unknown'}% '
        '(${value.batteryState.name})\n'
        'timestamp: ${DateTime.fromMillisecondsSinceEpoch(value.timestampMillis)}',
      ),
    );
  }
}
