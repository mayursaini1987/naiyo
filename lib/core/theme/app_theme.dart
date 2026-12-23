import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
      displayLarge: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w900,
        color: AppColorConstants.textPrimary,
      ),
      displayMedium: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      displaySmall: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: AppFontSizes.heading.sp,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: AppFontSizes.body.sp,
        fontWeight: FontWeight.w600,
        color: AppColorConstants.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: AppFontSizes.body.sp,
        color: AppColorConstants.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: AppFontSizes.body.sp,
        color: AppColorConstants.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: AppFontSizes.caption.sp,
        color: AppColorConstants.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: AppFontSizes.body.sp,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        fontSize: AppFontSizes.body.sp,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        fontSize: AppFontSizes.caption.sp,
      ),
    );

    final primaryTextTheme = textTheme.apply(
      bodyColor: AppColorConstants.white,
      displayColor: AppColorConstants.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      scaffoldBackgroundColor: AppColorConstants.white,
      cardTheme: const CardThemeData(color: AppColorConstants.cardSurface),
      canvasColor: AppColorConstants.white,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColorConstants.white,
        modalBackgroundColor: AppColorConstants.white,
        surfaceTintColor: AppColorConstants.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColorConstants.white,
        foregroundColor: AppColorConstants.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: AppFontSizes.heading.sp,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.textPrimary,
        ),
        toolbarTextStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColorConstants.cardSurface,
        hintStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textSecondary,
        ),
        labelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textSecondary,
        ),
        floatingLabelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.primary,
        ),
        helperStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.textSecondary,
        ),
        prefixStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
        suffixStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textSecondary,
        ),
        counterStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.textSecondary,
        ),
        errorStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: AppColorConstants.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: AppColorConstants.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: AppColorConstants.primary,
            width: 1.5.r,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: AppColorConstants.error,
            width: 1.2.r,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: AppColorConstants.error,
            width: 1.5.r,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColorConstants.primary,
          foregroundColor: AppColorConstants.white,
          minimumSize: Size.fromHeight(52.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          textStyle: TextStyle(
            fontSize: AppFontSizes.body.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: TextStyle(
            fontSize: AppFontSizes.body.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: TextStyle(
            fontSize: AppFontSizes.body.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: TextStyle(
            fontSize: AppFontSizes.body.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.white,
        ),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: AppFontSizes.heading.sp,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textSecondary,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedLabelStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.primary,
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          fontWeight: FontWeight.w600,
          color: AppColorConstants.textPrimary,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.textSecondary,
        ),
        leadingAndTrailingTextStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.textSecondary,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          color: AppColorConstants.white,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        textStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textPrimary,
        ),
      ),
    );
  }
}
