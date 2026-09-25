import 'package:flutter/material.dart';

import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../domain/entities/credentials_hint.dart';

class CredentialsHintView extends StatelessWidget {
  final ValueState<CredentialsHint> hint;
  final bool visible;
  final bool isSubmitting;
  final VoidCallback onInsert;
  final VoidCallback? onReload;

  const CredentialsHintView({
    super.key,
    required this.hint,
    required this.visible,
    required this.isSubmitting,
    required this.onInsert,
    this.onReload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (hint.isLoading && !hint.hasValue) {
      return Text(l10n.loading, textAlign: TextAlign.center);
    }

    final failure = hint.error;
    if (failure != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Row(
          children: [
            Expanded(
              child: Text(failure.message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
            if (onReload != null) MyButton.secondary(title: l10n.reload, isEnabled: !isSubmitting, onTap: onReload!),
          ],
        ),
      );
    }

    final value = hint.value;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: visible ? 1 : 0,
      child: Column(
        children: [
          Text(l10n.demoCredentialsDescription, textAlign: TextAlign.center),
          for (final row in [(l10n.username, value?.username), (l10n.password, value?.password)])
            Text('${row.$1}: ${row.$2}', style: const TextStyle(fontWeight: FontWeight.w500)),
          Row(
            spacing: 8,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MyButton.secondary(title: l10n.insert, isEnabled: !isSubmitting, onTap: onInsert),
              if (onReload != null)
                MyButton.secondary(
                  title: l10n.reload,
                  isEnabled: !isSubmitting,
                  showProgress: hint.isLoading,
                  onTap: onReload!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
