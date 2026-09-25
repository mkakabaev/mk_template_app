import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';

import 'package:app/l10n/l10n.dart';

import 'buttons.dart';

class MyErrorWidget extends StatelessWidget {
  final FutureOr<void> Function() onRetry;
  final MyError error;

  const MyErrorWidget({super.key, required this.onRetry, required this.error});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.somethingWentWrong, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              error.message,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            MyButton.secondary(title: l10n.retry, onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
