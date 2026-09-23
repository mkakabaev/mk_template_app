import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/credentials_hint.dart';
import '../../../domain/use_cases/get_credentials_hint.dart';
import '../../../domain/use_cases/sign_in.dart';

import 'bloc.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State createState() => _SignInPageState();
}

class _SignInPageState extends PageState<SignInPage, SignInBloc, SignInBlocState> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  @override
  bool get useBlocSelectors => true;

  @override
  SignInBloc createBloc() =>
      SignInBloc(host, getCredentialsHint: getIt<GetCredentialsHintUseCase>(), signIn: getIt<SignInUseCase>());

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
  void didBlocChange(BuildContext context, SignInBlocState blocState) {
    if (blocState.username != _usernameController.text) {
      _usernameController.text = blocState.username;
    }
    if (blocState.password != _passwordController.text) {
      _passwordController.text = blocState.password;
    }
  }

  @override
  Widget buildPage(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: host.dropFocus,
      child: Scaffold(
        // backgroundColor: Colors.orange[100],
        appBar: AppBar(title: Text(l10n.signIn)),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                blocSelector(
                  selector: (state) => state.usernameValidation,
                  builder: (context, validation) {
                    return MyTextField(
                      controller: _usernameController,
                      role: MyTextFieldRole.username,
                      label: l10n.username,
                      isRequired: true,
                      // autofocus: true,
                      validation: validation,
                    );
                  },
                ),
                blocSelector(
                  selector: (state) => state.passwordValidation,
                  builder: (context, validation) {
                    return MyTextField(
                      controller: _passwordController,
                      role: MyTextFieldRole.password,
                      label: l10n.password,
                      isRequired: true,
                      validation: validation,
                    );
                  },
                ),
                blocSelector(
                  selector: (state) => (canSubmit: state.canSubmit, isSubmitting: state.isSubmitting),
                  builder: (context, submit) {
                    return MyButton(
                      title: l10n.signIn,
                      isEnabled: submit.canSubmit,
                      showProgress: submit.isSubmitting,
                      onTap: bloc.signIn,
                      margin: const EdgeInsets.only(top: 20, bottom: 20),
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dontHaveAccount),
                    MyButton.secondary(title: l10n.signUp, onTap: bloc.signUp, margin: const EdgeInsets.only(left: 4)),
                  ],
                ),
                blocSelector(
                  selector: (state) => (hint: state.hint, showHint: state.showHint, isSubmitting: state.isSubmitting),
                  builder: (context, view) => _buildHint(context, view),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHint(BuildContext context, ({CredentialsHint? hint, bool showHint, bool isSubmitting}) view) {
    final l10n = context.l10n;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: view.showHint ? 1 : 0,
      child: Column(
        children: [
          const Divider(height: 40, endIndent: 20, indent: 20),
          Text(l10n.demoCredentialsDescription, textAlign: TextAlign.center),
          for (final r in [(l10n.username, view.hint?.username), (l10n.password, view.hint?.password)])
            Text('${r.$1}: ${r.$2}', style: const TextStyle(fontWeight: FontWeight.w500)),
          MyButton.secondary(title: l10n.insert, isEnabled: !view.isSubmitting, onTap: bloc.applyCredentialsHint),
        ],
      ),
    );
  }
}
