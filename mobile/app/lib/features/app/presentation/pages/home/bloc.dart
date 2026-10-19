import 'package:flutter/foundation.dart';

import 'package:equatable/equatable.dart';

import 'package:app/ui/ui.dart';

@immutable
final class HomePageBlocState extends Equatable {
  const HomePageBlocState();

  @override
  List<Object> get props => [];
}

class HomePageBloc extends PageBloc<HomePageBlocState> {
  factory HomePageBloc(PageHost pageHost) {
    return HomePageBloc._(const HomePageBlocState(), pageHost);
  }

  HomePageBloc._(super.initialState, super.pageHost);
}
