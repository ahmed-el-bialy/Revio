import 'dart:ui' show FontFeature;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme_extension.dart';

/// Typography tokens for Revio.
///
/// Uses IBM Plex Sans Arabic (supports both crisp Latin and natural Arabic glyphs).
/// Enforces restrained weights (400 / 500 / 600), zero letter-spacing on Arabic,
/// generous line-height in RTL, and tabular numerals for counters/stats.
class AppTextStyles {
  const AppTextStyles._();

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle _base(
    BuildContext context, {
    required double size,
    required FontWeight weight,
    required Color color,
    double? latinHeight,
    double arabicHeight = 1.55,
    double latinLetterSpacing = 0,
    bool tabular = false,
  }) {
    final isRtl = context.isRtl;
    return GoogleFonts.ibmPlexSansArabic(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: isRtl ? arabicHeight : (latinHeight ?? 1.35),
      letterSpacing: isRtl ? 0 : latinLetterSpacing,
      fontFeatures: tabular ? _tabular : null,
    );
  }

  /// Screen title / hero metric heading (e.g., Study, Library, Settings).
  static TextStyle display(BuildContext context, {Color? color}) => _base(
        context,
        size: 26,
        weight: FontWeight.w600,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.2,
        arabicHeight: 1.45,
        latinLetterSpacing: -0.4,
      );

  /// Section title or AppBar title.
  static TextStyle title(BuildContext context, {Color? color}) => _base(
        context,
        size: 18,
        weight: FontWeight.w600,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.25,
        arabicHeight: 1.5,
        latinLetterSpacing: -0.2,
      );

  /// Card heading or list item primary title.
  static TextStyle subtitle(BuildContext context, {Color? color}) => _base(
        context,
        size: 15,
        weight: FontWeight.w600,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.3,
        arabicHeight: 1.5,
      );

  /// Flashcard prompt / answer body text.
  static TextStyle cardBody(BuildContext context, {Color? color, double size = 20}) => _base(
        context,
        size: size,
        weight: FontWeight.w500,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.4,
        arabicHeight: 1.65,
      );

  /// Primary body copy.
  static TextStyle body(BuildContext context, {Color? color, FontWeight weight = FontWeight.w400}) =>
      _base(
        context,
        size: 14,
        weight: weight,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.4,
        arabicHeight: 1.6,
      );

  /// Secondary description / muted helper copy.
  static TextStyle secondary(BuildContext context, {Color? color}) => _base(
        context,
        size: 13,
        weight: FontWeight.w400,
        color: color ?? context.colors.textSecondary,
        latinHeight: 1.4,
        arabicHeight: 1.6,
      );

  /// Small metadata / badge / timestamp label.
  static TextStyle caption(BuildContext context, {Color? color, FontWeight weight = FontWeight.w500}) =>
      _base(
        context,
        size: 11.5,
        weight: weight,
        color: color ?? context.colors.textMuted,
        latinHeight: 1.3,
        arabicHeight: 1.5,
      );

  /// Numeric stat readout with tabular figures.
  static TextStyle statNumber(BuildContext context, {Color? color, double size = 24}) => _base(
        context,
        size: size,
        weight: FontWeight.w600,
        color: color ?? context.colors.textPrimary,
        latinHeight: 1.1,
        arabicHeight: 1.25,
        latinLetterSpacing: -0.3,
        tabular: true,
      );

  /// Button label.
  static TextStyle button(BuildContext context, {Color? color}) => _base(
        context,
        size: 14.5,
        weight: FontWeight.w600,
        color: color ?? context.colors.onAccent,
        latinHeight: 1.2,
        arabicHeight: 1.4,
      );

  /// Small chip / section header label.
  static TextStyle label(BuildContext context, {Color? color}) => _base(
        context,
        size: 12.5,
        weight: FontWeight.w500,
        color: color ?? context.colors.textSecondary,
        latinHeight: 1.25,
        arabicHeight: 1.5,
      );
}
