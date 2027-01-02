import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_drawer.dart';
import 'app_navigation_frame.dart';

/// Root shell hosting the responsive navigation and [AppDrawer].
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static final GlobalKey<ScaffoldState> shellScaffoldKey =
      GlobalKey<ScaffoldState>();

  static void openDrawer() {
    shellScaffoldKey.currentState?.openDrawer();
  }

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppNavigationFrame(
      scaffoldKey: shellScaffoldKey,
      drawer: const AppDrawer(),
      currentIndex: navigationShell.currentIndex,
      onDestinationSelected: _onDestinationSelected,
      onOpenDrawer: openDrawer,
      child: navigationShell,
    );
  }
}
