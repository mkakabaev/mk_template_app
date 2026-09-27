import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';

import './bloc.dart';

class HomePage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const HomePage({super.key, required this.navigationShell});

  @override
  State createState() => _HomePageState();
}

class _Tab {
  final IconData icon;

  const _Tab({required this.icon});
}

class _HomePageState extends PageState<HomePage, HomePageBloc, HomePageBlocState> {
  static const tabs = [_Tab(icon: Icons.edit_document), _Tab(icon: Icons.people), _Tab(icon: Icons.person)];

  @override
  HomePageBloc createBloc() => HomePageBloc(host);

  @override
  Widget buildPage(BuildContext context) {
    final labels = [context.l10n.posts, context.l10n.users, context.l10n.userProfile];
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        destinations: [
          for (final (index, tab) in tabs.indexed) NavigationDestination(icon: Icon(tab.icon), label: labels[index]),
        ],
        onDestinationSelected: (index) {
          widget.navigationShell.goBranch(index, initialLocation: index == widget.navigationShell.currentIndex);
        },
      ),
    );
  }
}
