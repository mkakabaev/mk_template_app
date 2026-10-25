import 'package:flutter/material.dart';

import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import '../../../../di/di.dart';
import '../../../domain/use_cases/get_credentials_hint.dart';
import '../../../domain/use_cases/sign_in.dart';
import '../../../navigation_ports.dart';
import '../../shared/credentials_hint_view.dart';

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
      .new(host, getCredentialsHint: getIt<GetCredentialsHintUseCase>(), signIn: getIt<SignInUseCase>());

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
        appBar: ComparisonAppBar.bloc(
          title: Text(l10n.signIn),
          riverpodPagesEnabled: getIt<RiverpodPagesGate>().enabled,
          onOpenRiverpod: () => getIt<SwitchToSignInRiverpod>().push(),
        ),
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
                    return AppTextField(
                      controller: _usernameController,
                      role: .username,
                      label: l10n.username,
                      isRequired: true,
                      validation: validation,
                    );
                  },
                ),
                blocSelector(
                  selector: (state) => state.passwordValidation,
                  builder: (context, validation) {
                    return AppTextField(
                      controller: _passwordController,
                      role: .password,
                      label: l10n.password,
                      isRequired: true,
                      validation: validation,
                    );
                  },
                ),
                blocSelector(
                  selector: (state) => (canSubmit: state.canSubmit, isSubmitting: state.isSubmitting),
                  builder: (context, submit) {
                    return Button(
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
                    Button.secondary(title: l10n.signUp, onTap: bloc.signUp, margin: const EdgeInsets.only(left: 4)),
                  ],
                ),
                const Divider(height: 40, endIndent: 20, indent: 20),
                blocSelector(
                  selector: (state) => (hint: state.hint, showHint: state.showHint, isSubmitting: state.isSubmitting),
                  builder: (context, view) {
                    return CredentialsHintView(
                      hint: view.hint,
                      visible: view.showHint,
                      isSubmitting: view.isSubmitting,
                      onInsert: bloc.applyCredentialsHint,
                      onReload: bloc.reloadCredentialsHint,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
