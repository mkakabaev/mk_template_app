import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

extension AsyncValueToValueState<T extends Object> on AsyncValue<T> {
  ValueState<T> get valueState {
    if (isLoading) {
      return ValueState.loading(value);
    }
    if (hasError) {
      return ValueState.loadFailed(MyError.from(error!), value);
    }
    final current = value;
    if (current != null) {
      return ValueState.loaded(current);
    }
    return ValueState.empty();
  }
}

extension MyAsyncErrorExtension<T> on AsyncError<T> {
  MyError get myError => MyError.from(error);
}
