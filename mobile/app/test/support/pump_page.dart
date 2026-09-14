import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [page] under a [MaterialApp] so theme, navigation, and
/// [ScaffoldMessenger] exist. Register fakes in GetIt before calling this if
/// the page looks them up in `createBloc()`.
Future<void> pumpPage(WidgetTester tester, Widget page) {
  return tester.pumpWidget(MaterialApp(home: page));
}
