import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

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

  SignInForm get _notifier => ref.read(signInFormProvider.notifier);

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController();
    _usernameController.addListener(() => _notifier.setUsername(_usernameController.text));

    _passwordController = TextEditingController();
    _passwordController.addListener(() => _notifier.setPassword(_passwordController.text));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(BuildContext context) {
    ref.listen(signInFormProvider, (_, next) {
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
                    final validation = ref.watch(signInFormProvider.select((state) => state.usernameValidation));
                    return AppTextField(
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
                    final validation = ref.watch(signInFormProvider.select((state) => state.passwordValidation));
                    return AppTextField(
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
                      signInFormProvider.select(
                        (state) => (canSubmit: state.canSubmit, isSubmitting: state.isSubmitting),
                      ),
                    );
                    return Button(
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
                    Button.secondary(title: l10n.signUp, onTap: _signUp, margin: const EdgeInsets.only(left: 4)),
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
    final error = await _notifier.signIn();
    if (!mounted || !host.isTopmost || error == null) {
      return;
    }
    host.showError(error);
  }

  void _signUp() {
    host.dropFocus();
    host.hideErrors();
    _notifier.clear();
    _notifier.openSignUp(transition: .flip);
  }

  void _syncControllers(SignInFormState next) {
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
    final hint = ref.watch(credentialsHintProvider);
    final fields = ref.watch(
      signInFormProvider.select(
        (state) => (username: state.username, password: state.password, isSubmitting: state.isSubmitting),
      ),
    );

    final hintValueState = hint.asValueState;
    final hintValue = hintValueState.value;

    return CredentialsHintView(
      hint: hintValueState,
      visible: hintValue != null && (fields.username != hintValue.username || fields.password != hintValue.password),
      isSubmitting: fields.isSubmitting,
      onInsert: () => _applyHint(ref, context),
      onReload: () => ref.invalidate(credentialsHintProvider),
    );
  }

  void _applyHint(WidgetRef ref, BuildContext context) {
    final hint = ref.read(credentialsHintProvider).value;
    if (hint == null) {
      assert(false);
      return;
    }

    final host = PageHostScope.of(context);
    host.dropFocus();
    host.hideErrors();

    ref.read(signInFormProvider.notifier).applyHint(hint);
  }
}
