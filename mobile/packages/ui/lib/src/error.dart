import 'dart:async';

import 'package:flutter/material.dart';

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';

import 'buttons.dart';
import 'error_localization.dart';

class ErrorPlate extends StatelessWidget {
  final FutureOr<void> Function() onRetry;
  final AppError error;
  final bool isOffline;
  final bool adjustForAppBar;

  const ErrorPlate({
    super.key,
    required this.onRetry,
    required this.error,
    this.isOffline = false,
    this.adjustForAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final String title;
    String? message;
    var canRetry = false;

    // Some errors are self explanatory, so we can show a simple message
    if (isOffline) {
      title = error.text(isOffline: true, l10n: l10n);
    } else {
      final localized = error.text(isOffline: false, l10n: l10n);
      switch (error.type) {
        case .notFound:
          title = localized;
        default:
          title = l10n.somethingWentWrong;
          message = localized;
          canRetry = true;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(30),
      child: SizedBox(
        width: .infinity,
        child: Column(
          spacing: 4,
          mainAxisAlignment: .center,
          children: [
            Text(title, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),

            if (message != null)
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary),
                textAlign: TextAlign.center,
              ),

            if (canRetry)
              Padding(
                padding: const .only(top: 4),
                child: Button.secondary(title: l10n.retry, onTap: onRetry),
              ),

            if (adjustForAppBar) const SizedBox(height: kToolbarHeight),
          ],
        ),
      ),
    );
  }
}
