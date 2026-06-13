import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'summit_palette.dart';

/// Legacy static dark tokens — prefer [SummitPalette] via [BuildContext.summitPalette].
abstract final class SummitColors {
  static const background = Color(0xFF0A0A0A);
  static const surface = Color(0xFF141414);
  static const surfaceElevated = Color(0xFF1C1C1C);
  static const surfaceCard = Color(0xFF222222);
  static const border = Color(0xFF2E2E2E);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9CA3AF);
  static const textMuted = Color(0xFF6B7280);
  static const accent = Color(0xFFE23744);
  static const accentSoft = Color(0x33E23744);
  static const success = Color(0xFF22C55E);
  static const chipBg = Color(0xFF2A2A2A);
  static const searchBg = Color(0xFF1A1A1A);
}

abstract final class SummitText {
  static TextStyle displayFor(SummitPalette p) => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle titleFor(SummitPalette p) => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      );

  static TextStyle bodyFor(SummitPalette p) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: p.textPrimary,
      );

  static TextStyle captionFor(SummitPalette p) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: p.textSecondary,
      );

  static TextStyle labelFor(SummitPalette p) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: p.textSecondary,
        letterSpacing: 0.8,
      );

  static TextStyle get display => displayFor(SummitPalette.dark);
  static TextStyle get title => titleFor(SummitPalette.dark);
  static TextStyle get body => bodyFor(SummitPalette.dark);
  static TextStyle get caption => captionFor(SummitPalette.dark);
  static TextStyle get label => labelFor(SummitPalette.dark);
  static TextStyle get price => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: SummitColors.textPrimary,
      );
}

class SummitTheme {
  static ThemeData get dark => _build(SummitPalette.dark, Brightness.dark);
  static ThemeData get light => _build(SummitPalette.light, Brightness.light);

  static ThemeData _build(SummitPalette palette, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      extensions: [palette],
      colorScheme: brightness == Brightness.dark
          ? ColorScheme.dark(
              primary: palette.accent,
              secondary: palette.accent,
              surface: palette.surface,
              onPrimary: Colors.white,
              onSurface: palette.textPrimary,
            )
          : ColorScheme.light(
              primary: palette.accent,
              secondary: palette.accent,
              surface: palette.surface,
              onPrimary: Colors.white,
              onSurface: palette.textPrimary,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        titleTextStyle: SummitText.titleFor(palette),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: palette.surface,
        selectedItemColor: palette.accent,
        unselectedItemColor: palette.textMuted,
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: Colors.white,
      ),
      dividerColor: palette.border,
      cardColor: palette.surfaceCard,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.searchBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        hintStyle: SummitText.bodyFor(palette).copyWith(color: palette.textMuted),
      ),
    );
  }
}
