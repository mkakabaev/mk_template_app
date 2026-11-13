import 'package:material_ui/material_ui.dart';

import 'package:app/di/di.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import 'bloc.dart';

class const BadRoutePage({required final Uri uri, super.key}) extends StatefulWidget {
  @override
  State createState() => _BadRoutePageState();
}

class _BadRoutePageState() extends PageState<BadRoutePage, BadRoutePageBloc, BadRoutePageBlocState> {
  @override
  BadRoutePageBloc createBloc() => .new(host, homeRoute: getIt());

  @override
  Widget buildPage(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.oops)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.unableToOpen(widget.uri.toString()), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Button(title: l10n.goHome, onTap: bloc.goHome),
          ],
        ),
      ),
    );
  }
}
