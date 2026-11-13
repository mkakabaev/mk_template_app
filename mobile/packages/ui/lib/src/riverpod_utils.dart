import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

/// Like [ProviderContainer.defaultRetry], but also skips domain [AppError]s.
///
/// Riverpod's default only skips [Error]. [AppError] is an [Exception], so without
/// this, failed providers keep auto-retrying and stay in loading instead of
/// surfacing the failure for UI handling.
Duration? skipAppErrorRetry(int retryCount, Object error) {
  if (error is AppError) {
    return null;
  }
  return ProviderContainer.defaultRetry(retryCount, error);
}

extension AsyncValueToValueState<T extends Object> on AsyncValue<T> {
  /// Convert any AsyncValue to a ValueState.
  ValueState<T> get asValueState {
    if (isLoading) {
      return ValueState.loading(value);
    }

    final error = asError;
    if (error != null) {
      return ValueState.loadFailed(AppError.from(error.error), value);
    }

    final current = value;
    if (current != null) {
      return ValueState.loaded(current);
    }

    return ValueState.empty();
  }
}

extension AsyncValueStateExtension<T extends ValueState<S>, S extends Object> on AsyncValue<T> {
  /// Sometimes we need only a pair of value && error
  (S? value, AppError? error, bool isLoading) unpack() {
    final valueState = asData?.value;
    var error = valueState?.error;
    if (error == null) {
      final asyncError = asError?.error;
      if (asyncError != null) {
        error = AppError.from(asyncError);
      }
    }
    return (valueState?.value, error, valueState?.isLoading ?? false);
  }
}
