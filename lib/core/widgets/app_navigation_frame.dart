import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'app_navigation_bar.dart';

/// Adapts app navigation by width: bottom bar on phones, rail on wider screens.
class AppNavigationFrame extends StatelessWidget {
  const AppNavigationFrame({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onOpenDrawer,
    this.scaffoldKey,
    this.drawer,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onOpenDrawer;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Widget? drawer;

  static const double compactBreakpoint = 600;
  static const double extendedBreakpoint = 1200;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < compactBreakpoint) {
          return Scaffold(
            key: scaffoldKey,
            drawer: drawer,
            body: child,
            bottomNavigationBar: AppNavigationBar(
              currentIndex: currentIndex,
              onTap: onDestinationSelected,
            ),
          );
        }

        final extended = width >= extendedBreakpoint;
        return Scaffold(
          key: scaffoldKey,
          drawer: drawer,
          body: Row(
            children: [
              _AppNavigationRail(
                currentIndex: currentIndex,
                onDestinationSelected: onDestinationSelected,
                onOpenDrawer: onOpenDrawer,
                extended: extended,
              ),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}

class _AppNavigationRail extends StatelessWidget {
  const _AppNavigationRail({
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onOpenDrawer,
    required this.extended,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onOpenDrawer;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: BorderDirectional(
          end: BorderSide(
            color: colors.hairline,
            width: AppSizes.hairlineWidth,
          ),
        ),
      ),
      child: SafeArea(
        child: NavigationRailTheme(
          data: NavigationRailThemeData(
            backgroundColor: colors.surface,
            indicatorColor: colors.accentSoft,
            selectedIconTheme: IconThemeData(
              color: colors.accent,
              size: AppSizes.iconMd,
            ),
            unselectedIconTheme: IconThemeData(
              color: colors.textMuted,
              size: AppSizes.iconMd,
            ),
            selectedLabelTextStyle: AppTextStyles.label(
              context,
              color: colors.accent,
            ).copyWith(fontWeight: FontWeight.w600),
            unselectedLabelTextStyle: AppTextStyles.label(
              context,
              color: colors.textMuted,
            ),
          ),
          child: NavigationRail(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            extended: extended,
            labelType: extended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            groupAlignment: -0.7,
            leading: Padding(
              padding: EdgeInsetsDirectional.only(
                top: AppSizes.cardPadding / 2,
                bottom: AppSizes.cardPadding,
              ),
              child: IconButton(
                onPressed: onOpenDrawer,
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                icon: const Icon(CupertinoIcons.line_horizontal_3),
              ),
            ),
            destinations: [
              for (final destination in appNavigationDestinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: Text(destination.labelKey.tr()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
