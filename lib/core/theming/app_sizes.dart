import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared geometry tokens (nested radii, control heights, icon sizes).
class AppSizes {
  const AppSizes._();

  // Radii (nested: outer card 16 -> inner control 10..12, sheet 20)
  static double get radiusXs => 6.r;
  static double get radiusSm => 10.r;
  static double get radiusMd => 12.r;
  static double get radiusLg => 16.r;
  static double get radiusXl => 20.r;
  static double get radiusFull => 999.r;

  // Component heights. Height-scaled (.h) controls grew ~16% on tall phones,
  // making buttons look oversized; physical radius scaling keeps them compact.
  static double get buttonHeight => 46.r;
  static double get buttonHeightSm => 44.r;
  static double get inputHeight => 46.r;
  static double get navBarHeight => 64.r;
  static double get minTapTarget => 44.r;

  // Icon sizes
  static double get iconXs => 14.sp;
  static double get iconSm => 18.sp;
  static double get iconMd => 22.sp;
  static double get iconLg => 28.sp;

  // Status dot
  static double get categoryDot => 7.r;

  // Border widths
  static const double hairlineWidth = 1.0;
  static const double selectedBorderWidth = 1.5;

  // Layout
  static double get pagePadding => 16.w;
  static double get cardPadding => 16.w;
  static double get sectionGap => 20.h;
  static double get itemGap => 10.h;
  static const double maxContentWidth = 640.0;
}
