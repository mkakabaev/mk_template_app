import 'package:flutter/material.dart';

import 'package:app/assets/assets.dart';
import 'package:app/di/di.dart';
import 'package:ui/ui.dart';

import 'bloc.dart';

class LaunchPage extends StatefulWidget {
  const LaunchPage({super.key});

  @override
  State createState() => _LaunchPageState();
}

class _LaunchPageState extends PageState<LaunchPage, LaunchPageBloc, LaunchPageBlocState> {
  @override
  LaunchPageBloc createBloc() => .new(host, authRouterGate: getIt());

  @override
  Widget buildPage(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final color = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: colors.launchBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.2),
              duration: const Duration(milliseconds: 1000),
              builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
              child: Assets.images.logo.image(color: color),
            ),

            AppProgressIndicator(valueColor: color.withValues(alpha: 0.1)),
          ],
        ),
      ),
    );
  }
}
