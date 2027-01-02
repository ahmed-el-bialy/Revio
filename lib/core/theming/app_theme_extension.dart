import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Semantic theme extension exposed on [ThemeData] for both Dark and Light modes.
/// Access cleanly via `context.colors`.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.scaffoldBg,
    required this.surface,
    required this.cardSurface,
    required this.elevatedSurface,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.error,
    required this.onDanger,
    required this.favorite,
    required this.favoriteSoft,
  });

  final Color scaffoldBg;
  final Color surface;
  final Color cardSurface;
  final Color elevatedSurface;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color error;
  final Color onDanger;
  final Color favorite;
  final Color favoriteSoft;

  static const AppThemeExtension dark = AppThemeExtension(
    scaffoldBg: AppColors.darkScaffold,
    surface: AppColors.darkSurface,
    cardSurface: AppColors.darkCard,
    elevatedSurface: AppColors.darkElevated,
    hairline: AppColors.darkHairline,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    accent: AppColors.darkAccent,
    accentSoft: AppColors.darkAccentSoft,
    onAccent: AppColors.darkOnAccent,
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    error: AppColors.darkError,
    onDanger: AppColors.darkOnDanger,
    favorite: AppColors.darkFavorite,
    favoriteSoft: AppColors.darkFavoriteSoft,
  );

  static const AppThemeExtension light = AppThemeExtension(
    scaffoldBg: AppColors.lightScaffold,
    surface: AppColors.lightSurface,
    cardSurface: AppColors.lightCard,
    elevatedSurface: AppColors.lightElevated,
    hairline: AppColors.lightHairline,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    accent: AppColors.lightAccent,
    accentSoft: AppColors.lightAccentSoft,
    onAccent: AppColors.lightOnAccent,
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    error: AppColors.lightError,
    onDanger: AppColors.lightOnDanger,
    favorite: AppColors.lightFavorite,
    favoriteSoft: AppColors.lightFavoriteSoft,
  );

  @override
  AppThemeExtension copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? cardSurface,
    Color? elevatedSurface,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? error,
    Color? onDanger,
    Color? favorite,
    Color? favoriteSoft,
  }) {
    return AppThemeExtension(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surface: surface ?? this.surface,
      cardSurface: cardSurface ?? this.cardSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onDanger: onDanger ?? this.onDanger,
      favorite: favorite ?? this.favorite,
      favoriteSoft: favoriteSoft ?? this.favoriteSoft,
    );
  }

  @override
  AppThemeExtension lerp(
    covariant ThemeExtension<AppThemeExtension>? other,
    double t,
  ) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t) ?? scaffoldBg,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t) ?? cardSurface,
      elevatedSurface:
          Color.lerp(elevatedSurface, other.elevatedSurface, t) ??
          elevatedSurface,
      hairline: Color.lerp(hairline, other.hairline, t) ?? hairline,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      error: Color.lerp(error, other.error, t) ?? error,
      onDanger: Color.lerp(onDanger, other.onDanger, t) ?? onDanger,
      favorite: Color.lerp(favorite, other.favorite, t) ?? favorite,
      favoriteSoft:
          Color.lerp(favoriteSoft, other.favoriteSoft, t) ?? favoriteSoft,
    );
  }
}

extension AppThemeExtensionX on BuildContext {
  AppThemeExtension get colors =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.dark;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  Color topicColor(String? category, {Color? fallback}) =>
      AppColors.dotForCategory(
        category,
        fallback ?? colors.accent,
        isDark: isDarkMode,
      );
}
