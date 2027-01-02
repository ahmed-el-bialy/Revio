import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_sizes.dart';
import 'app_theme_extension.dart';

class AppThemes {
  const AppThemes._();

  static ThemeData get darkTheme =>
      _buildTheme(brightness: Brightness.dark, ext: AppThemeExtension.dark);

  static ThemeData get lightTheme =>
      _buildTheme(brightness: Brightness.light, ext: AppThemeExtension.light);

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppThemeExtension ext,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseTextTheme = isDark
        ? ThemeData.dark(useMaterial3: true).textTheme
        : ThemeData.light(useMaterial3: true).textTheme;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: ext.accent,
      onPrimary: ext.onAccent,
      secondary: ext.accent,
      onSecondary: ext.onAccent,
      error: ext.error,
      onError: isDark ? const Color(0xFF1A0707) : Colors.white,
      surface: ext.surface,
      onSurface: ext.textPrimary,
      surfaceContainerHighest: ext.elevatedSurface,
      onSurfaceVariant: ext.textSecondary,
      outline: ext.hairline,
      outlineVariant: ext.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ext.scaffoldBg,
      canvasColor: ext.surface,
      dividerColor: ext.hairline,
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(baseTextTheme)
          .apply(bodyColor: ext.textPrimary, displayColor: ext.textPrimary),
      extensions: [ext],
      appBarTheme: AppBarTheme(
        backgroundColor: ext.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ext.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: ext.textPrimary, size: 22),
      ),
      cardTheme: CardThemeData(
        color: ext.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          side: BorderSide(color: ext.hairline, width: AppSizes.hairlineWidth),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: ext.hairline,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ext.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          side: BorderSide(color: ext.hairline, width: AppSizes.hairlineWidth),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ext.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalBackgroundColor: ext.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusXl),
          ),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: ext.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ext.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: ext.accentSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: ext.accent, size: 22);
          }
          return IconThemeData(color: ext.textMuted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final base = GoogleFonts.ibmPlexSansArabic(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? ext.accent
                : ext.textMuted,
          );
          return base;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(
            color: ext.hairline,
            width: AppSizes.hairlineWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(
            color: ext.hairline,
            width: AppSizes.hairlineWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: ext.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: ext.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: ext.error, width: 1.5),
        ),
        hintStyle: GoogleFonts.ibmPlexSansArabic(
          color: ext.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: ext.elevatedSurface,
        contentTextStyle: GoogleFonts.ibmPlexSansArabic(
          color: ext.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(color: ext.hairline),
        ),
      ),
      splashFactory: InkRipple.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
