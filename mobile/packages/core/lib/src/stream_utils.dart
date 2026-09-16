import 'dart:async';

import 'package:rxdart/rxdart.dart';

extension MyStreamExtensions<T> on Stream<T> {
  Future<S> firstOfType<S extends T>() => expand<S>((s) => s is S ? [s] : []).first;
  
  Future<T> firstOfNonType<S extends T>() => expand<T>((s) => s is S ? [] : [s]).first;
}

extension MyBehaviorStreamExtensions<T> on BehaviorSubject<T> {
  bool addDistinct(T value) {
    if (!hasValue || value != this.value) {
      addSafe(value);
      return true;
    }
    return false;
  }
}

extension MySubjectExtensions<T> on Subject<T> {
  void addSafe(T value) {
    if (!isClosed) {
      add(value);
    }
  }
}
