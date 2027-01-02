import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_theme_extension.dart';

/// One primary destination shared by the bottom bar and wide navigation rail.
class AppNavigationDestination {
  const AppNavigationDestination({
    required this.icon,
    required this.selectedIcon,
    required this.labelKey,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String labelKey;
}

const List<AppNavigationDestination> appNavigationDestinations = [
  AppNavigationDestination(
    icon: CupertinoIcons.house,
    selectedIcon: CupertinoIcons.house_fill,
    labelKey: 'nav.home',
  ),
  AppNavigationDestination(
    icon: CupertinoIcons.book,
    selectedIcon: CupertinoIcons.book_fill,
    labelKey: 'nav.study',
  ),
  AppNavigationDestination(
    icon: CupertinoIcons.checkmark_shield,
    selectedIcon: CupertinoIcons.checkmark_shield_fill,
    labelKey: 'nav.quiz',
  ),
  AppNavigationDestination(
    icon: CupertinoIcons.collections,
    selectedIcon: CupertinoIcons.collections_solid,
    labelKey: 'nav.library',
  ),
];

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.hairline,
            width: AppSizes.hairlineWidth,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: [
          for (final destination in appNavigationDestinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.labelKey.tr(),
            ),
        ],
      ),
    );
  }
}
