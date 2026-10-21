import 'package:flutter/foundation.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mk_kit/mk_kit.dart';

import 'page_host.dart';

abstract class PageBloc<BLOC_STATE> extends Cubit<BLOC_STATE> {
  @protected
  final disposeBag = DisposeBag();

  @protected
  final PageHost pageHost;

  PageBloc(super.initialState, this.pageHost) {
    disposeBag.name = "$runtimeType";
  }

  @override
  Future<void> close() {
    disposeBag.dispose();
    return super.close();
  }

  void emitSafe(BLOC_STATE state) {
    if (!isClosed) {
      emit(state);
    }
  }
}
