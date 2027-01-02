import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

/// 4px-grid spacing helpers following project conventions.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static SizedBox v(double height) => SizedBox(height: height.h);
  static SizedBox h(double width) => SizedBox(width: width.w);

  static SizedBox get vXs => v(xs);
  static SizedBox get vSm => v(sm);
  static SizedBox get vMd => v(md);
  static SizedBox get vLg => v(lg);
  static SizedBox get vXl => v(xl);
  static SizedBox get vXxl => v(xxl);

  static SizedBox get hXs => h(xs);
  static SizedBox get hSm => h(sm);
  static SizedBox get hMd => h(md);
  static SizedBox get hLg => h(lg);
  static SizedBox get hXl => h(xl);

  static SliverToBoxAdapter sliverV(double height) =>
      SliverToBoxAdapter(child: SizedBox(height: height.h));
}

SizedBox verticalSpacing(double height) => SizedBox(height: height.h);
SizedBox horizontalSpacing(double width) => SizedBox(width: width.w);
