import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Application Material 3 theme configuration.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColorConstants.primary,
      primary: AppColorConstants.primary,
      secondary: AppColorConstants.accent,
      secondaryContainer: AppColorConstants.secondaryContainer,
      surface: AppColorConstants.surface,
      error: AppColorConstants.error,
    );

    final textTheme = ThemeData.light().textTheme.copyWith(
      displayLarge: const TextStyle(
        fontSize: AppFontSizes.displayLarge,
        fontWeight: FontWeight.w900,
        color: AppColorConstants.textPrimary,
      ),
      displayMedium: const TextStyle(
        fontSize: AppFontSizes.displayMedium,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      displaySmall: const TextStyle(
        fontSize: AppFontSizes.displaySmall,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      headlineLarge: const TextStyle(
        fontSize: AppFontSizes.pageTitle,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      headlineMedium: const TextStyle(
        fontSize: AppFontSizes.headingLarge,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      headlineSmall: const TextStyle(
        fontSize: AppFontSizes.heading,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      titleLarge: const TextStyle(
        fontSize: AppFontSizes.titleLarge,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      titleMedium: const TextStyle(
        fontSize: AppFontSizes.title,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      titleSmall: const TextStyle(
        fontSize: AppFontSizes.titleSmall,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      bodyLarge: const TextStyle(
        fontSize: AppFontSizes.body,
        color: AppColorConstants.textPrimary,
      ),
      bodyMedium: const TextStyle(
        fontSize: AppFontSizes.body,
        color: AppColorConstants.textPrimary,
      ),
      bodySmall: const TextStyle(
        fontSize: AppFontSizes.subtitle,
        color: AppColorConstants.textSecondary,
      ),
      labelLarge: const TextStyle(
        fontSize: AppFontSizes.button,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: const TextStyle(
        fontSize: AppFontSizes.label,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: const TextStyle(
        fontSize: AppFontSizes.caption,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColorConstants.surface,
      cardTheme: const CardThemeData(color: AppColorConstants.cardSurface),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColorConstants.surface,
        foregroundColor: AppColorConstants.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: AppFontSizes.title,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColorConstants.cardSurface,
        hintStyle: const TextStyle(
          fontSize: AppFontSizes.body,
          color: AppColorConstants.textSecondary,
        ),
        labelStyle: const TextStyle(
          fontSize: AppFontSizes.body,
          color: AppColorConstants.textSecondary,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: AppFontSizes.label,
          color: AppColorConstants.primary,
        ),
        errorStyle: const TextStyle(
          fontSize: AppFontSizes.caption,
          color: AppColorConstants.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColorConstants.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColorConstants.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColorConstants.primary,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColorConstants.primary,
          foregroundColor: AppColorConstants.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: AppFontSizes.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: const TextStyle(
            fontSize: AppFontSizes.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontSize: AppFontSizes.body,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(
          fontSize: AppFontSizes.body,
          color: AppColorConstants.white,
        ),
      ),
    );
  }
}
