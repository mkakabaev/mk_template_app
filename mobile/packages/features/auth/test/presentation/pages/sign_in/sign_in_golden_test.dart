import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:auth/auth.dart';
import 'package:auth/auth_ui.dart';
import 'package:auth/di/di.dart';
import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/testing.dart';
import 'package:ui/ui.dart';

import '../../../support/fakes/auth_fakes.dart';
import '../../../support/test_get_it.dart';

/// Committed PNG is produced on Linux (same as PR CI). On macOS/Windows the
/// page is still pumped; the pixel compare is skipped unless updating goldens.
bool get _shouldCompareGoldens => Platform.isLinux || autoUpdateGoldenFiles;

void main() {
  setUpAll(loadTestFonts);
  setUp(() async {
    await resetTestGetIt();
    getIt
      ..registerSingleton<RiverpodPagesGate>(FakeRiverpodPagesGate())
      ..registerSingleton<SwitchToSignInRiverpod>(_NoopSwitchToSignInRiverpod())
      ..registerSingleton<OpenSignUp>(RecordingOpenSignUp());
  });
  tearDown(resetTestGetIt);

  testWidgets('Sign In with credentials hint', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    getIt
      ..registerSingleton<GetCredentialsHintUseCase>(
        FakeGetCredentialsHintUseCase(Result.value(const CredentialsHint(username: 'ada', password: 'secret'))),
      )
      ..registerSingleton<SignInUseCase>(FakeSignInUseCase());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          colorScheme: AppTheme.light.colorScheme,
          extensions: AppTheme.light.extensions.values,
          fontFamily: 'Roboto',
        ),
        home: const SignInPage(),
      ),
    );
    await tester.pump();
    // Settle AnimatedOpacity on the hint block.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Username: ada'), findsOneWidget);
    expect(tester.takeException(), isNull);

    if (!_shouldCompareGoldens) {
      return;
    }

    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sign_in.png'));
  }, tags: ['golden']);
}

class _NoopSwitchToSignInRiverpod implements SwitchToSignInRiverpod {
  @override
  void push() {}
}
