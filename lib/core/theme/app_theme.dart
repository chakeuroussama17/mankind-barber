import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static ThemeData dark() {
    const p = AppPalette.dark;

    final colorScheme = ColorScheme.dark(
      primary: p.gold,
      onPrimary: p.onGold,
      secondary: p.gold,
      onSecondary: p.onGold,
      surface: p.surface,
      onSurface: p.textPrimary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceHigh,
      surfaceContainerHighest: p.surfaceHighest,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      outlineVariant: p.border,
      error: p.danger,
      onError: p.onGold,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background,
      extensions: const [p],
    );

    final textTheme = _textTheme(base.textTheme, p);

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: p.textPrimary,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.gold,
          foregroundColor: p.onGold,
          disabledBackgroundColor: p.surfaceHighest,
          disabledForegroundColor: p.textMuted,
          minimumSize: const Size.fromHeight(54),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          backgroundColor: p.surface,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: p.border),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.gold,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: p.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(color: p.textSecondary),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: p.gold),
        prefixIconColor: p.textMuted,
        suffixIconColor: p.textMuted,
        border: fieldBorder(p.border),
        enabledBorder: fieldBorder(p.border),
        focusedBorder: fieldBorder(p.gold, 1.4),
        errorBorder: fieldBorder(p.danger),
        focusedErrorBorder: fieldBorder(p.danger, 1.4),
        errorStyle: textTheme.bodySmall?.copyWith(color: p.danger),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surfaceHigh,
        contentTextStyle: textTheme.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.gold),
      iconTheme: IconThemeData(color: p.textPrimary),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, AppPalette p) {
    final poppins = GoogleFonts.poppinsTextTheme(
      base,
    ).apply(bodyColor: p.textPrimary, displayColor: p.textPrimary);
    return poppins.copyWith(
      headlineLarge: poppins.headlineLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: poppins.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: poppins.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleLarge: poppins.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: poppins.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: poppins.bodyMedium?.copyWith(color: p.textSecondary),
      bodySmall: poppins.bodySmall?.copyWith(color: p.textMuted),
      labelLarge: poppins.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 15,
        letterSpacing: 0.2,
      ),
    );
  }
}
