import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Revio's calm, focused Dark and Light palettes.
///
/// The cool sky-blue identity is anchored in a single chrome accent per theme.
/// [categoryDotColors] are strictly for small 6–8px status dots, never large fills.
class AppColors {
  const AppColors._();

  // ── Dark Palette (calm graphite / slate) ───────────────────────────────────
  static const Color darkScaffold = Color(0xFF0C1017);
  static const Color darkSurface = Color(0xFF121822);
  static const Color darkCard = Color(0xFF171F2C);
  static const Color darkElevated = Color(0xFF1E2838);
  static const Color darkHairline = Color(0xFF232F42);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
  static const Color darkAccent = Color(0xFF38BDF8);
  static const Color darkOnAccent = Color(0xFF08111A);
  static const Color darkAccentSoft = Color(0x1F38BDF8); // 12%
  static const Color darkSuccess = Color(0xFF34D399);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkError = Color(0xFFF87171);

  // ── Light Palette (soft paper / crisp ink) ─────────────────────────────────
  static const Color lightScaffold = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFECF0F5);
  static const Color lightHairline = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightAccent = Color(0xFF0284C7);
  static const Color lightOnAccent = Color(0xFFFFFFFF);
  static const Color lightAccentSoft = Color(0x1A0284C7); // 10%
  static const Color lightSuccess = Color(0xFF059669);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightError = Color(0xFFDC2626);

  // ── Comprehensive Compatibility Aliases ───────────────────────────────────
  static const Color darkBackground = Color(0xFF0C1017);
  static const Color surfaceDark = Color(0xFF121822);
  static const Color cardSurface = Color(0xFF171F2C);
  static const Color favoriteColor = Color(0xFFEC4899);
  static const Color oceanBlue = Color(0xFF0369A1);
  static const Color error = Color(0xFFF87171);
  static const Color success = Color(0xFF34D399);
  static const Color primaryCyan = Color(0xFF38BDF8);
  static const Color primaryTeal = Color(0xFF38BDF8);
  static const Color iceBlue = Color(0xFFF1F5F9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lavenderGray = Color(0xFF94A3B8);
  static const Color cyberCyan = Color(0xFF0284C7);
  static const Color errorRed = Color(0xFFF87171);
  static const Color softAmber = Color(0xFFFBBF24);
  static const Color indigoAccent = Color(0xFF8B5CF6);

  // ── Small dot indicators only (6–8px) ──────────────────────────────────────
  static const Map<String, Color> categoryDotColors = {
    'Science': Color(0xFF0EA5E9),
    'Math': Color(0xFF6366F1),
    'Language': Color(0xFF3B82F6),
    'History': Color(0xFFEC4899),
    'Geography': Color(0xFF8B5CF6),
    'Technology': Color(0xFF10B981),
    'General': Color(0xFF64748B),
    'No Topic': Color(0xFF64748B),
  };

  static const Map<String, Color> categoryColors = categoryDotColors;

  static Color dotForCategory(String? category, Color fallback) {
    if (category == null || category.isEmpty) return fallback;
    return categoryDotColors[category] ?? fallback;
  }
}
