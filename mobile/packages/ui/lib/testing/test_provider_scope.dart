import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../src/riverpod_utils.dart';

/// [ProviderScope] for widget tests — matches app [main] retry policy.
///
/// Skips Riverpod auto-retry for domain [AppError]s so failed providers surface
/// immediately instead of staying in loading.
class TestProviderScope extends StatelessWidget {
  final Widget child;

  const TestProviderScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(retry: skipAppErrorRetry, child: child);
  }
}
