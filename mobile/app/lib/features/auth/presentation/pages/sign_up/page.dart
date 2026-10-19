import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/use_cases/sign_up.dart';

import 'bloc.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State createState() => _SignUpPageState();
}

class _SignUpPageState extends PageState<SignUpPage, SignUpPageBloc, SignUpPageBlocState> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  @override
  SignUpPageBloc createBloc() => .new(host, signUp: getIt<SignUpUseCase>());

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController(text: bloc.state.username);
    _usernameController.addListener(() {
      bloc.setUsername(_usernameController.text);
    });

    _passwordController = TextEditingController(text: bloc.state.password);
    _passwordController.addListener(() {
      bloc.setPassword(_passwordController.text);
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void didBlocChange(BuildContext context, SignUpPageBlocState blocState) {
    if (blocState.username != _usernameController.text) {
      _usernameController.text = blocState.username;
    }
    if (blocState.password != _passwordController.text) {
      _passwordController.text = blocState.password;
    }
  }

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    final isSubmitting = blocState.isSubmitting;
    final l10n = context.l10n;
    return GestureDetector(
      onTap: host.dropFocus,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.signUp)),
        body: SingleChildScrollView(
          child: Padding(
            padding: const .all(20),
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .stretch,
              children: [
                AppTextField(
                  controller: _usernameController,
                  role: .username,
                  label: l10n.username,
                  isRequired: true,
                  validation: blocState.usernameValidation,
                ),
                AppTextField(
                  controller: _passwordController,
                  role: .password,
                  label: l10n.password,
                  isRequired: true,
                  validation: blocState.passwordValidation,
                ),
                Button(
                  title: l10n.signUp,
                  isEnabled: blocState.canSubmit,
                  showProgress: isSubmitting,
                  onTap: bloc.signUp,
                  margin: const .only(top: 20, bottom: 20),
                ),
                Row(
                  mainAxisAlignment: .center,
                  children: [
                    Text(l10n.alreadyHaveAccount),
                    Button.secondary(title: l10n.signIn, onTap: bloc.goToSignIn, margin: const .only(left: 4)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
