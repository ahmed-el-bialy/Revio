import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_theme_extension.dart';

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
          NavigationDestination(
            icon: const Icon(CupertinoIcons.house),
            selectedIcon: const Icon(CupertinoIcons.house_fill),
            label: 'nav.home'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(CupertinoIcons.rectangle_stack),
            selectedIcon: const Icon(CupertinoIcons.rectangle_stack_fill),
            label: 'nav.study'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(CupertinoIcons.checkmark_shield),
            selectedIcon: const Icon(CupertinoIcons.checkmark_shield_fill),
            label: 'nav.quiz'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(CupertinoIcons.collections),
            selectedIcon: const Icon(CupertinoIcons.collections_solid),
            label: 'nav.library'.tr(),
          ),
        ],
      ),
    );
  }
}
