import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_drawer.dart';
import 'app_navigation_bar.dart';

/// Root scaffold hosting the 4-tab [NavigationBar] and [AppDrawer].
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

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
    return Scaffold(
      key: shellScaffoldKey,
      drawer: const AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: AppNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onDestinationSelected,
      ),
    );
  }
}
