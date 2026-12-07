import 'package:flutter/material.dart';

@immutable
class KartoraTokens extends ThemeExtension<KartoraTokens> {
  const KartoraTokens({
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.line,
    required this.brand,
    required this.brandSoft,
    required this.warm,
    required this.warmSoft,
    required this.danger,
    required this.dangerSoft,
  });

  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color line;
  final Color brand;
  final Color brandSoft;
  final Color warm;
  final Color warmSoft;
  final Color danger;
  final Color dangerSoft;

  static const light = KartoraTokens(
    canvas: Color(0xFFFAF9F5),
    surface: Color(0xFFFFFFFF),
    subtle: Color(0xFFF1F5F0),
    ink: Color(0xFF132219),
    inkSecondary: Color(0xFF4A5D50),
    inkMuted: Color(0xFF6F8275),
    line: Color(0xFFDDE5DD),
    brand: Color(0xFF15803D),
    brandSoft: Color(0xFFDCFCE7),
    warm: Color(0xFFD97706),
    warmSoft: Color(0xFFFEF3C7),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFEE2E2),
  );

  @override
  KartoraTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? subtle,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? line,
    Color? brand,
    Color? brandSoft,
    Color? warm,
    Color? warmSoft,
    Color? danger,
    Color? dangerSoft,
  }) {
    return KartoraTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      subtle: subtle ?? this.subtle,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      line: line ?? this.line,
      brand: brand ?? this.brand,
      brandSoft: brandSoft ?? this.brandSoft,
      warm: warm ?? this.warm,
      warmSoft: warmSoft ?? this.warmSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  KartoraTokens lerp(covariant ThemeExtension<KartoraTokens>? other, double t) {
    if (other is! KartoraTokens) return this;
    return KartoraTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      line: Color.lerp(line, other.line, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      warm: Color.lerp(warm, other.warm, t)!,
      warmSoft: Color.lerp(warmSoft, other.warmSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
    );
  }
}

ThemeData buildKartoraTheme() {
  const t = KartoraTokens.light;
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: t.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: t.brand,
      primary: t.brand,
      surface: t.surface,
      error: t.danger,
    ),
    extensions: const [t],
    appBarTheme: AppBarTheme(
      backgroundColor: t.surface,
      foregroundColor: t.ink,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.brand, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.brand,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.ink,
        side: BorderSide(color: t.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
  );
}

extension KartoraThemeContext on BuildContext {
  KartoraTokens get tokens =>
      Theme.of(this).extension<KartoraTokens>() ?? KartoraTokens.light;
}
