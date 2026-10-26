import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

extension AsyncValueToValueState<T extends Object> on AsyncValue<T> {
  /// Convert any AsyncValue to a ValueState.
  ValueState<T> get asValueState {
    if (isLoading) {
      return ValueState.loading(value);
    }

    final error = this.error;
    if (error != null) {
      return ValueState.loadFailed(AppError.from(error), value);
    }

    final current = value;
    if (current != null) {
      return ValueState.loaded(current);
    }

    return ValueState.empty();
  }
}

extension AsyncValueStateExtension<T extends ValueState<S>, S extends Object> on AsyncValue<T> {
  /// Sometime we need only a pair of value && error
  (S? value, AppError? error, bool isLoading) unpack() {
    final valueState = asData?.value;
    final error = valueState?.error ?? AppError.fromOptional(asError?.error);
    return (valueState?.value, error, valueState?.isLoading ?? false);
  }
}
