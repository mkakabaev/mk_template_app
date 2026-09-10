import 'package:core/core.dart';
import 'package:flutter/material.dart';

abstract interface class PageHost {
  void showError(MyError error);
  void hideErrors();
  bool get isTopmost;
  void dropFocus();
}

class DefaultPageHost implements PageHost {
  final BuildContext _context;

  const DefaultPageHost(this._context);

  @override
  void showError(MyError error) {
    if (!_context.mounted) {
      return;
    }

    final theme = Theme.of(_context);
    final _ = ScaffoldMessenger.maybeOf(_context)?.showSnackBar(
      SnackBar(
        content: Text(error.message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onError)),
        backgroundColor: theme.colorScheme.error,
      ),
    );
  }

  @override
  void hideErrors() {
    if (!_context.mounted) {
      return;
    }
    ScaffoldMessenger.maybeOf(_context)?.hideCurrentSnackBar();
  }

  @override
  bool get isTopmost {
    if (_context.mounted && ModalRoute.of(_context)?.isCurrent == true) {
      return true;
    }
    return false;
  }

  @override
  void dropFocus() {
    FocusScope.of(_context).requestFocus(FocusNode());
  }
}
