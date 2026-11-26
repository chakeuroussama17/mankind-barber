import 'package:flutter/material.dart';

/// Raw brand colors. Only theme files may reference these directly;
/// screens read colors through `context.palette` or `Theme.of(context)`.
abstract final class BrandColors {
  static const background = Color(0xFF111111);
  static const surface = Color(0xFF1E1E1E);
  static const surfaceHigh = Color(0xFF282828);
  static const surfaceHighest = Color(0xFF383838);
  static const border = Color(0xFF2E2E2E);
  static const gold = Color(0xFFDAB977);
  static const goldDeep = Color(0xFFA9844A);
  static const textPrimary = Color(0xFFF2EFE8);
  static const textSecondary = Color(0xFFA8A49C);
  static const textMuted = Color(0xFF6E6B66);
  static const success = Color(0xFF6FCF97);
  static const warning = Color(0xFFE2B54A);
  static const danger = Color(0xFFE5736B);
}

/// Semantic color tokens exposed to widgets as a [ThemeExtension].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.border,
    required this.gold,
    required this.goldSoft,
    required this.goldDeep,
    required this.onGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const dark = AppPalette(
    background: BrandColors.background,
    surface: BrandColors.surface,
    surfaceHigh: BrandColors.surfaceHigh,
    surfaceHighest: BrandColors.surfaceHighest,
    border: BrandColors.border,
    gold: BrandColors.gold,
    goldSoft: Color(0x26DAB977), // gold @ 15%
    goldDeep: BrandColors.goldDeep,
    onGold: BrandColors.background,
    textPrimary: BrandColors.textPrimary,
    textSecondary: BrandColors.textSecondary,
    textMuted: BrandColors.textMuted,
    success: BrandColors.success,
    warning: BrandColors.warning,
    danger: BrandColors.danger,
  );

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color border;
  final Color gold;
  final Color goldSoft;
  final Color goldDeep;
  final Color onGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? surfaceHighest,
    Color? border,
    Color? gold,
    Color? goldSoft,
    Color? goldDeep,
    Color? onGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      border: border ?? this.border,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      goldDeep: goldDeep ?? this.goldDeep,
      onGold: onGold ?? this.onGold,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceHigh: l(surfaceHigh, other.surfaceHigh),
      surfaceHighest: l(surfaceHighest, other.surfaceHighest),
      border: l(border, other.border),
      gold: l(gold, other.gold),
      goldSoft: l(goldSoft, other.goldSoft),
      goldDeep: l(goldDeep, other.goldDeep),
      onGold: l(onGold, other.onGold),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      danger: l(danger, other.danger),
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
