import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import './app_navigation.dart';

class AppScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppScaffold({required this.navigationShell, super.key});

  @override
  Widget build(BuildContext context) {
    // Calculate nav bar height to add as bottom padding to content
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    // Nav bar: 8+8 vertical padding + 22 icon height + bottom safe area = ~88dp
    const navBarHeight = 80.0;
    final totalBottomPadding =
        navBarHeight + (bottomPadding > 0 ? bottomPadding : 16);

    return Scaffold(
      extendBody: true,
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: MediaQuery.of(
            context,
          ).padding.copyWith(bottom: totalBottomPadding),
        ),
        child: navigationShell,
      ),
      bottomNavigationBar: AppNavigation(navigationShell: navigationShell),
    );
  }
}
