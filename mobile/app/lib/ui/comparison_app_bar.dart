import 'package:flutter/material.dart';

import 'package:app/app_config.dart';
import 'package:app/di/di.dart';

/// App bar for a BLoC page and its Riverpod counterpart.
///
/// [ComparisonAppBar.bloc] shows a button that opens the Riverpod page when
/// [AppConfig.riverpodPages] is enabled. [ComparisonAppBar.riverpod] has no
/// actions and a distinct tint.
class ComparisonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final VoidCallback? _onOpenRiverpod;
  final bool _isRiverpod;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  const ComparisonAppBar.bloc({super.key, required this.title, required VoidCallback onOpenRiverpod})
    : _onOpenRiverpod = onOpenRiverpod,
      _isRiverpod = false;

  const ComparisonAppBar.riverpod({super.key, required this.title}) : _onOpenRiverpod = null, _isRiverpod = true;

  @override
  Widget build(BuildContext context) {
    final openRiverpod = _onOpenRiverpod;
    final showRiverpodAction = !_isRiverpod && openRiverpod != null && getIt<AppConfig>().riverpodPages;

    final colorScheme = Theme.of(context).colorScheme;
    return AppBar(
      title: title,
      backgroundColor: _isRiverpod ? colorScheme.secondaryContainer : null,
      foregroundColor: _isRiverpod ? colorScheme.onSecondaryContainer : null,
      actions: showRiverpodAction ? [TextButton(onPressed: openRiverpod, child: const Text('Riverpod'))] : null,
    );
  }
}
