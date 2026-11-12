import 'package:flutter/foundation.dart';

import 'package:equatable/equatable.dart';
import 'package:ui/ui.dart';

@immutable
final class const HomePageBlocState() extends Equatable {
  @override
  List<Object> get props => [];
}

class HomePageBloc extends PageBloc<HomePageBlocState> {
  factory(PageHost pageHost) {
    return ._(const HomePageBlocState(), pageHost);
  }

  new _(super.initialState, super.pageHost);
}
