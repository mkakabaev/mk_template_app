import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/core.dart';

import './bloc.dart';

class HomePage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const HomePage({super.key, required this.navigationShell});

  @override
  State createState() => _HomePageState();
}

class _Tab {
  final String label;
  final IconData icon;

  const _Tab({required this.label, required this.icon});
}

class _HomePageState extends PageState<HomePage, HomePageBloc, HomePageBlocState> {
  static const tabs = [
    _Tab(label: "Posts", icon: Icons.edit_document),
    _Tab(label: "User Profile", icon: Icons.person),
  ];

  @override
  HomePageBloc createBloc() => HomePageBloc(controller);

  @override
  Widget buildPage(BuildContext context, HomePageBlocState blocState) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        destinations: [for (final tab in tabs) NavigationDestination(icon: Icon(tab.icon), label: tab.label)],
        onDestinationSelected: (index) {
          widget.navigationShell.goBranch(index, initialLocation: index == widget.navigationShell.currentIndex);
        },
      ),
    );
  }
}
