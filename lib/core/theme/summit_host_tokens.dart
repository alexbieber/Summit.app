import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Legacy tokens for secondary screens (guests, scanner). Prefer summit_theme.dart.
abstract final class EfColors {
  static const backgroundBase = Color(0xFF0D0D0F);
  static const background = Color(0xFF12131B);
  static const surfaceCard = Color(0xFF161618);
  static const surfaceModal = Color(0xFF1E1E22);
  static const surfaceContainer = Color(0xFF1E1F27);
  static const surfaceContainerLow = Color(0xFF1A1B23);
  static const surfaceContainerHigh = Color(0xFF292932);
  static const surfaceVariant = Color(0xFF34343D);
  static const borderSubtle = Color(0xFF2A2A32);
  static const textPrimary = Color(0xFFF2F2F4);
  static const textSecondary = Color(0xFF8A8A9A);
  static const outline = Color(0xFF8F8FA0);
  static const accentElectric = Color(0xFF5B6CF9);
  static const accentSubtle = Color(0x1A5B6CF9);
  static const champagneGold = Color(0xFFC8A882);
  static const ivoryLight = Color(0xFFFAF8F5);
  static const successEmerald = Color(0xFF34D399);
  static const errorSoft = Color(0xFFF87171);
  static const brick = Color(0xFF9B4E4E);
  static const sage = Color(0xFF8E9B8D);
  static const statsStrip = Color(0xFFEDE3D6);
  static const onTertiaryFixed = Color(0xFF311300);
  static const navBarBg = Color(0xFF181B34);
  static const navInactive = Color(0xFF8F95CC);
  static const scannerBg = Color(0xFF1A1714);
  static const warningAmber = Color(0xFFC8963C);
  static const scrim = Color(0xB8000000);
  static const onSurface = Color(0xFFE3E1ED);
}

abstract final class EfSpacing {
  static const marginX = 20.0;
  static const innerCard = 20.0;
  static const section = 32.0;
  static const navHeight = 64.0;
}

abstract final class EfText {
  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 1.5,
        color: EfColors.textPrimary,
      );

  static TextStyle get bodyLg => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: EfColors.textPrimary,
      );

  static TextStyle get headlineSm => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: EfColors.textPrimary,
      );

  static TextStyle get headlineMd => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: EfColors.textPrimary,
      );

  static TextStyle get labelCaps => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 1,
        letterSpacing: 0.04 * 12,
        fontWeight: FontWeight.w600,
        color: EfColors.textSecondary,
      );

  static TextStyle get cormorantDisplay => GoogleFonts.cormorantGaramond(
        fontSize: 32,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: EfColors.textPrimary,
      );

  static TextStyle get cormorantTitle => GoogleFonts.cormorantGaramond(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: EfColors.textPrimary,
      );

  static TextStyle get mono => GoogleFonts.spaceMono(
        fontSize: 14,
        color: EfColors.textSecondary,
      );
}
