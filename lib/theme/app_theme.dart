import 'package:flutter/material.dart';

/// Custom color palette inspired by RF instrumentation (dark mode)
/// and crisp engineering blueprint vellum (light mode).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.gridLine,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSecondary,
    required this.accentAmber,
    required this.navGlass,
  });

  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color gridLine;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSecondary;
  final Color accentAmber;
  final Color navGlass;

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF080D12),
    surface: Color(0xFF0F1720),
    surfaceElevated: Color(0xFF15202D),
    border: Color(0xFF1E2D3D),
    borderStrong: Color(0xFF2D455C),
    gridLine: Color(0xFF13202E),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF7D91A8),
    accent: Color(0xFF22D3EE),
    accentSecondary: Color(0xFF34D399),
    accentAmber: Color(0xFFF59E0B),
    navGlass: Color(0xCC0A1118),
  );

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF4F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEBF1F6),
    border: Color(0xFFD5E0EA),
    borderStrong: Color(0xFF9EB4C8),
    gridLine: Color(0xFFE3ECF3),
    textPrimary: Color(0xFF0B141E),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF0891B2),
    accentSecondary: Color(0xFF059669),
    accentAmber: Color(0xFFD97706),
    navGlass: Color(0xDDF4F7FA),
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? borderStrong,
    Color? gridLine,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSecondary,
    Color? accentAmber,
    Color? navGlass,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      gridLine: gridLine ?? this.gridLine,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      accentAmber: accentAmber ?? this.accentAmber,
      navGlass: navGlass ?? this.navGlass,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      accentAmber: Color.lerp(accentAmber, other.accentAmber, t)!,
      navGlass: Color.lerp(navGlass, other.navGlass, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppFonts {
  const AppFonts._();

  static const String display = 'Space Grotesk';
  static const String body = 'Inter';
  static const String mono = 'JetBrains Mono';

  static const List<String> displayFallback = [
    'Segoe UI',
    'SF Pro Display',
    'Roboto',
    'sans-serif',
  ];

  static const List<String> bodyFallback = [
    'Segoe UI',
    'Roboto',
    'Helvetica Neue',
    'sans-serif',
  ];

  static const List<String> monoFallback = [
    'Cascadia Code',
    'Consolas',
    'Menlo',
    'monospace',
  ];

  static TextStyle displayStyle({
    required double size,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double height = 1.12,
    double letterSpacing = -0.6,
  }) {
    return TextStyle(
      fontFamily: display,
      fontFamilyFallback: displayFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle bodyStyle({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.55,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: body,
      fontFamilyFallback: bodyFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle monoStyle({
    required double size,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double height = 1.35,
    double letterSpacing = 0.6,
  }) {
    return TextStyle(
      fontFamily: mono,
      fontFamilyFallback: monoFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? AppPalette.dark : AppPalette.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.bg,
    fontFamily: AppFonts.body,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: isDark ? const Color(0xFF041016) : Colors.white,
      secondary: palette.accentSecondary,
      onSecondary: isDark ? const Color(0xFF04130C) : Colors.white,
      tertiary: palette.accentAmber,
      onTertiary: isDark ? const Color(0xFF1A1000) : Colors.white,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      outline: palette.border,
      outlineVariant: palette.gridLine,
    ),
    extensions: [palette],
    dividerColor: palette.border,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.surfaceElevated,
      contentTextStyle: AppFonts.monoStyle(
        size: 12.5,
        color: palette.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.accent.withValues(alpha: 0.45)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.borderStrong),
      ),
      textStyle: AppFonts.monoStyle(size: 11.5, color: palette.textPrimary),
    ),
  );
}
