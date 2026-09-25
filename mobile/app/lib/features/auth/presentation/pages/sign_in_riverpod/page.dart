import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:app/ui/ui.dart';

import '../../shared/credentials_hint_view.dart';

import 'notifier.dart';

class SignInPageRiverpod extends RiverpodPage {
  const SignInPageRiverpod({super.key, super.host});

  @override
  RiverpodPageState<SignInPageRiverpod> createState() => _SignInPageRiverpodState();
}

class _SignInPageRiverpodState extends RiverpodPageState<SignInPageRiverpod> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController();
    _usernameController.addListener(() {
      ref.read(signInPageRiverpodProvider.notifier).setUsername(_usernameController.text);
    });

    _passwordController = TextEditingController();
    _passwordController.addListener(() {
      ref.read(signInPageRiverpodProvider.notifier).setPassword(_passwordController.text);
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(BuildContext context) {
    ref.listen(signInPageRiverpodProvider, (_, next) {
      _syncControllers(next);
    });

    final l10n = context.l10n;
    return GestureDetector(
      onTap: host.dropFocus,
      child: Scaffold(
        appBar: ComparisonAppBar.riverpod(title: Text(l10n.signIn)),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Consumer(
                  builder: (context, ref, _) {
                    final validation = ref.watch(
                      signInPageRiverpodProvider.select((state) => state.usernameValidation),
                    );
                    return MyTextField(
                      controller: _usernameController,
                      role: .username,
                      label: l10n.username,
                      isRequired: true,
                      validation: validation,
                    );
                  },
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final validation = ref.watch(
                      signInPageRiverpodProvider.select((state) => state.passwordValidation),
                    );
                    return MyTextField(
                      controller: _passwordController,
                      role: .password,
                      label: l10n.password,
                      isRequired: true,
                      validation: validation,
                    );
                  },
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final submit = ref.watch(
                      signInPageRiverpodProvider.select(
                        (state) => (canSubmit: state.canSubmit, isSubmitting: state.isSubmitting),
                      ),
                    );
                    return MyButton(
                      title: l10n.signIn,
                      isEnabled: submit.canSubmit,
                      showProgress: submit.isSubmitting,
                      onTap: () => unawaited(_signIn()),
                      margin: const EdgeInsets.only(top: 20, bottom: 20),
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dontHaveAccount),
                    MyButton.secondary(title: l10n.signUp, onTap: _signUp, margin: const EdgeInsets.only(left: 4)),
                  ],
                ),

                const Divider(height: 40, endIndent: 20, indent: 20),
                const _CredentialsHint(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    host.dropFocus();
    host.hideErrors();
    final error = await ref.read(signInPageRiverpodProvider.notifier).signIn();
    if (!mounted || !host.isTopmost || error == null) {
      return;
    }
    host.showError(error);
  }

  void _signUp() {
    host.dropFocus();
    host.hideErrors();
    ref.read(signInPageRiverpodProvider.notifier).clear();
    getIt<SignUpRoute>().go(transition: .flip);
  }

  void _syncControllers(SignInPageRiverpodState next) {
    if (next.username != _usernameController.text) {
      _usernameController.text = next.username;
    }
    if (next.password != _passwordController.text) {
      _passwordController.text = next.password;
    }
  }
}

class _CredentialsHint extends ConsumerWidget {
  const _CredentialsHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hintState = ref.watch(credentialsHintProvider);
    final fields = ref.watch(
      signInPageRiverpodProvider.select(
        (state) => (username: state.username, password: state.password, isSubmitting: state.isSubmitting),
      ),
    );
    final hint = hintState.valueState;
    final value = hint.value;
    final host = PageHostScope.of(context);

    return CredentialsHintView(
      hint: hint,
      visible: value != null && (fields.username != value.username || fields.password != value.password),
      isSubmitting: fields.isSubmitting,
      onInsert: () => _applyHint(host, ref),
      onReload: () => ref.invalidate(credentialsHintProvider),
    );
  }

  void _applyHint(PageHost host, WidgetRef ref) {
    final hint = ref.read(credentialsHintProvider).value;
    if (hint == null) {
      assert(false);
      return;
    }
    host.dropFocus();
    host.hideErrors();
    ref.read(signInPageRiverpodProvider.notifier).applyHint(hint);
  }
}
