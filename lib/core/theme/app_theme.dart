import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'app_decorations.dart';

/// Main theme configuration for the HomeCare app.
/// Matches the web application's visual design.
class AppTheme {
  AppTheme._();

  /// Light theme (default)
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // Colors
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.primaryForeground,
      secondary: AppColors.secondary,
      onSecondary: AppColors.secondaryForeground,
      error: AppColors.destructive,
      onError: AppColors.destructiveForeground,
      surface: AppColors.card,
      onSurface: AppColors.cardForeground,
    ),

    scaffoldBackgroundColor: AppColors.background,

    // App Bar
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.card,
      foregroundColor: AppColors.foreground,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: AppTypography.h3.copyWith(color: AppColors.primary),
    ),

    // Cards
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderRadiusXxl,
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),

    // Elevated Buttons (Primary)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryForeground,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusLg),
        textStyle: AppTypography.button,
      ),
    ),

    // Outlined Buttons
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.foreground,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusLg),
        textStyle: AppTypography.button,
      ),
    ),

    // Text Buttons
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusLg),
        textStyle: AppTypography.button,
      ),
    ),

    // Input Decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColors.destructive),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColors.destructive, width: 2),
      ),
      labelStyle: AppTypography.body.copyWith(color: AppColors.mutedForeground),
      hintStyle: AppTypography.body.copyWith(color: AppColors.mutedForeground),
      errorStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.destructive,
      ),
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),

    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.muted,
      labelStyle: AppTypography.bodySmall,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusMd),
    ),

    // Bottom Navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.card,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.mutedForeground,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // Dialog
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusXxl),
    ),

    // Bottom Sheet
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
    ),

    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.foreground,
      contentTextStyle: AppTypography.body.copyWith(color: AppColors.card),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusLg),
      behavior: SnackBarBehavior.floating,
    ),

    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.muted,
    ),

    // Floating Action Button
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.primaryForeground,
      elevation: 4,
    ),

    // Icon
    iconTheme: const IconThemeData(color: AppColors.foreground, size: 24),

    // Text
    textTheme: TextTheme(
      displayLarge: AppTypography.h1.copyWith(color: AppColors.foreground),
      displayMedium: AppTypography.h2.copyWith(color: AppColors.foreground),
      displaySmall: AppTypography.h3.copyWith(color: AppColors.foreground),
      headlineMedium: AppTypography.h3.copyWith(color: AppColors.foreground),
      headlineSmall: AppTypography.h4.copyWith(color: AppColors.foreground),
      titleLarge: AppTypography.h3.copyWith(color: AppColors.foreground),
      titleMedium: AppTypography.bodyMedium.copyWith(
        color: AppColors.foreground,
      ),
      titleSmall: AppTypography.bodySmall.copyWith(color: AppColors.foreground),
      bodyLarge: AppTypography.body.copyWith(color: AppColors.foreground),
      bodyMedium: AppTypography.body.copyWith(color: AppColors.foreground),
      bodySmall: AppTypography.bodySmall.copyWith(color: AppColors.foreground),
      labelLarge: AppTypography.button.copyWith(color: AppColors.foreground),
      labelMedium: AppTypography.bodySmall.copyWith(
        color: AppColors.foreground,
      ),
      labelSmall: AppTypography.caption.copyWith(
        color: AppColors.mutedForeground,
      ),
    ),
  );

  /// Dark theme
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: const ColorScheme.dark(
      primary: AppColorsDark.primary,
      onPrimary: AppColorsDark.primaryForeground,
      secondary: AppColorsDark.secondary,
      onSecondary: AppColorsDark.secondaryForeground,
      error: AppColors.destructive,
      onError: AppColors.destructiveForeground,
      surface: AppColorsDark.card,
      onSurface: AppColorsDark.cardForeground,
    ),

    scaffoldBackgroundColor: AppColorsDark.background,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColorsDark.card,
      foregroundColor: AppColorsDark.foreground,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: AppTypography.h3.copyWith(color: AppColorsDark.primary),
    ),

    cardTheme: CardThemeData(
      color: AppColorsDark.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderRadiusXxl,
        side: const BorderSide(color: AppColorsDark.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColorsDark.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColorsDark.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColorsDark.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.borderRadiusLg,
        borderSide: const BorderSide(color: AppColorsDark.primary, width: 2),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColorsDark.border,
      thickness: 1,
      space: 1,
    ),

    textTheme: TextTheme(
      displayLarge: AppTypography.h1.copyWith(color: AppColorsDark.foreground),
      displayMedium: AppTypography.h2.copyWith(color: AppColorsDark.foreground),
      displaySmall: AppTypography.h3.copyWith(color: AppColorsDark.foreground),
      headlineMedium: AppTypography.h3.copyWith(
        color: AppColorsDark.foreground,
      ),
      headlineSmall: AppTypography.h4.copyWith(color: AppColorsDark.foreground),
      titleLarge: AppTypography.h3.copyWith(color: AppColorsDark.foreground),
      titleMedium: AppTypography.bodyMedium.copyWith(
        color: AppColorsDark.foreground,
      ),
      titleSmall: AppTypography.bodySmall.copyWith(
        color: AppColorsDark.foreground,
      ),
      bodyLarge: AppTypography.body.copyWith(color: AppColorsDark.foreground),
      bodyMedium: AppTypography.body.copyWith(color: AppColorsDark.foreground),
      bodySmall: AppTypography.bodySmall.copyWith(
        color: AppColorsDark.foreground,
      ),
      labelLarge: AppTypography.button.copyWith(
        color: AppColorsDark.foreground,
      ),
      labelMedium: AppTypography.bodySmall.copyWith(
        color: AppColorsDark.foreground,
      ),
      labelSmall: AppTypography.caption.copyWith(
        color: AppColorsDark.mutedForeground,
      ),
    ),
  );
}
