import 'package:flutter/material.dart';

/// Semantic Summit colors for light and dark themes.
@immutable
class SummitPalette extends ThemeExtension<SummitPalette> {
  const SummitPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceCard,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.chipBg,
    required this.searchBg,
    required this.success,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceCard;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color chipBg;
  final Color searchBg;
  final Color success;

  static const dark = SummitPalette(
    background: Color(0xFF0A0A0A),
    surface: Color(0xFF141414),
    surfaceElevated: Color(0xFF1C1C1C),
    surfaceCard: Color(0xFF222222),
    border: Color(0xFF2E2E2E),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
    accent: Color(0xFFE23744),
    accentSoft: Color(0x33E23744),
    chipBg: Color(0xFF2A2A2A),
    searchBg: Color(0xFF1A1A1A),
    success: Color(0xFF22C55E),
  );

  static const light = SummitPalette(
    background: Color(0xFFF5F5F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceCard: Color(0xFFFFFFFF),
    border: Color(0xFFE5E7EB),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    textMuted: Color(0xFF9CA3AF),
    accent: Color(0xFFE23744),
    accentSoft: Color(0x1AE23744),
    chipBg: Color(0xFFF3F4F6),
    searchBg: Color(0xFFF9FAFB),
    success: Color(0xFF16A34A),
  );

  @override
  SummitPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceCard,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? chipBg,
    Color? searchBg,
    Color? success,
  }) {
    return SummitPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      chipBg: chipBg ?? this.chipBg,
      searchBg: searchBg ?? this.searchBg,
      success: success ?? this.success,
    );
  }

  @override
  SummitPalette lerp(ThemeExtension<SummitPalette>? other, double t) {
    if (other is! SummitPalette) return this;
    return SummitPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      searchBg: Color.lerp(searchBg, other.searchBg, t)!,
      success: Color.lerp(success, other.success, t)!,
    );
  }
}

extension SummitPaletteContext on BuildContext {
  SummitPalette get summitPalette =>
      Theme.of(this).extension<SummitPalette>() ?? SummitPalette.dark;
}
