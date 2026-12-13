import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum SkykidThemeMode {
  dark('Dark Glass', Icons.dark_mode_outlined),
  light('Light Glass', Icons.light_mode_outlined),
  night('Red Night', Icons.visibility_outlined);

  const SkykidThemeMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

@immutable
class SkykidColors extends ThemeExtension<SkykidColors> {
  const SkykidColors({
    required this.mode,
    required this.background,
    required this.backgroundOrbA,
    required this.backgroundOrbB,
    required this.glassFill,
    required this.glassFillStrong,
    required this.glassBorder,
    required this.glassHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSoft,
    required this.starGold,
    required this.success,
    required this.warning,
    required this.danger,
    required this.muted,
  });

  final SkykidThemeMode mode;
  final Color background;
  final Color backgroundOrbA;
  final Color backgroundOrbB;
  final Color glassFill;
  final Color glassFillStrong;
  final Color glassBorder;
  final Color glassHighlight;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentSoft;
  final Color starGold;
  final Color success;
  final Color warning;
  final Color danger;
  final Color muted;

  bool get isDark => mode != SkykidThemeMode.light;
  bool get isNightMode => mode == SkykidThemeMode.night;

  static const darkGlass = SkykidColors(
    mode: SkykidThemeMode.dark,
    background: Color(0xFF060913),
    backgroundOrbA: Color(0xFF312E81),
    backgroundOrbB: Color(0xFF0E7490),
    glassFill: Color(0xA610172A),
    glassFillStrong: Color(0xD9141D33),
    glassBorder: Color(0x3DFFFFFF),
    glassHighlight: Color(0x2BFFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    accent: Color(0xFF7C8CFF),
    accentSoft: Color(0x2E7C8CFF),
    starGold: Color(0xFFF5C563),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    muted: Color(0xFF475569),
  );

  static const lightGlass = SkykidColors(
    mode: SkykidThemeMode.light,
    background: Color(0xFFEDF2FA),
    backgroundOrbA: Color(0xFFA5B4FC),
    backgroundOrbB: Color(0xFF67E8F9),
    glassFill: Color(0xBDFFFFFF),
    glassFillStrong: Color(0xE6FFFFFF),
    glassBorder: Color(0xCCFFFFFF),
    glassHighlight: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    accent: Color(0xFF4338CA),
    accentSoft: Color(0x1F4338CA),
    starGold: Color(0xFFD97706),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFDC2626),
    muted: Color(0xFF94A3B8),
  );

  static const redNight = SkykidColors(
    mode: SkykidThemeMode.night,
    background: Color(0xFF090305),
    backgroundOrbA: Color(0xFF58101C),
    backgroundOrbB: Color(0xFF330A14),
    glassFill: Color(0xB319070C),
    glassFillStrong: Color(0xE0220A11),
    glassBorder: Color(0x52C94A5E),
    glassHighlight: Color(0x2BFCA5A5),
    textPrimary: Color(0xFFFECDD3),
    textSecondary: Color(0xFFC97A86),
    accent: Color(0xFFF43F5E),
    accentSoft: Color(0x2EF43F5E),
    starGold: Color(0xFFFDA4AF),
    success: Color(0xFFFB7185),
    warning: Color(0xFFE11D48),
    danger: Color(0xFFFF4D6D),
    muted: Color(0xFF6B2331),
  );

  static SkykidColors fromMode(SkykidThemeMode mode) {
    switch (mode) {
      case SkykidThemeMode.dark:
        return darkGlass;
      case SkykidThemeMode.light:
        return lightGlass;
      case SkykidThemeMode.night:
        return redNight;
    }
  }

  @override
  SkykidColors copyWith({SkykidThemeMode? mode}) {
    return SkykidColors.fromMode(mode ?? this.mode);
  }

  @override
  SkykidColors lerp(ThemeExtension<SkykidColors>? other, double t) {
    if (other is! SkykidColors) return this;
    return SkykidColors(
      mode: t < 0.5 ? mode : other.mode,
      background: Color.lerp(background, other.background, t)!,
      backgroundOrbA: Color.lerp(backgroundOrbA, other.backgroundOrbA, t)!,
      backgroundOrbB: Color.lerp(backgroundOrbB, other.backgroundOrbB, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassFillStrong: Color.lerp(glassFillStrong, other.glassFillStrong, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      starGold: Color.lerp(starGold, other.starGold, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

extension SkykidThemeX on BuildContext {
  SkykidColors get skykid =>
      Theme.of(this).extension<SkykidColors>() ?? SkykidColors.darkGlass;
}

class AppTheme {
  static ThemeData build(SkykidThemeMode mode) {
    final c = SkykidColors.fromMode(mode);
    final isLight = mode == SkykidThemeMode.light;
    final baseTheme = isLight ? ThemeData.light() : ThemeData.dark();

    final textTheme = GoogleFonts.ibmPlexSansTextTheme(baseTheme.textTheme).apply(
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isLight ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: c.background,
      colorScheme: (isLight ? const ColorScheme.light() : const ColorScheme.dark())
          .copyWith(
        primary: c.accent,
        secondary: c.accent,
        surface: c.glassFillStrong,
        error: c.danger,
        onPrimary: isLight ? Colors.white : const Color(0xFF070B14),
        onSurface: c.textPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      extensions: [c],
    );
  }

  static const tabular = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
