import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../routing/route_names.dart';
import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'app_drawer_tile.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _navigateTo(BuildContext context, String routeName) {
    Navigator.of(context).pop();
    context.pushNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Drawer(
      width: 280.w,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 20.h, 20.w, 16.h),
              child: Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(
                      CupertinoIcons.layers_alt_fill,
                      color: colors.accent,
                      size: 20.sp,
                    ),
                  ),
                  AppSpacing.hMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.title(context),
                        ),
                        Text(
                          'app.subtitle'.tr(),
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: colors.hairline),
            Expanded(
              child: ListView(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 10.w,
                  vertical: 12.h,
                ),
                children: [
                  AppDrawerTile(
                    icon: CupertinoIcons.plus_square,
                    label: 'nav.add_card'.tr(),
                    onTap: () => _navigateTo(context, RouteNames.addCard),
                  ),
                  AppDrawerTile(
                    icon: CupertinoIcons.tag,
                    label: 'nav.topics'.tr(),
                    onTap: () => _navigateTo(context, RouteNames.topics),
                  ),
                  AppDrawerTile(
                    icon: CupertinoIcons.clock,
                    label: 'nav.history'.tr(),
                    onTap: () => _navigateTo(context, RouteNames.quizHistory),
                  ),
                  AppSpacing.vSm,
                  Divider(color: colors.hairline),
                  AppSpacing.vSm,
                  AppDrawerTile(
                    icon: CupertinoIcons.gear,
                    label: 'nav.settings'.tr(),
                    onTap: () => _navigateTo(context, RouteNames.settings),
                  ),
                ],
              ),
            ),
            Divider(color: colors.hairline),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 20.w,
                vertical: 14.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppConstants.appName,
                    style: AppTextStyles.caption(context),
                  ),
                  Text(
                    AppConstants.appVersion,
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
