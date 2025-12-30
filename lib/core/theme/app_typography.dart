import 'package:flutter/material.dart';

/// Typography styles matching the web application's Montserrat-based system.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Montserrat';

  // ========================================
  // Font Weights
  // ========================================
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // ========================================
  // Heading Styles
  // ========================================
  
  /// Large page titles (30px, bold, tight tracking)
  static TextStyle get h1 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: bold,
    letterSpacing: -0.5,
    height: 1.2,
  );

  /// Section headers (24px, semibold)
  static TextStyle get h2 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: semiBold,
    height: 1.3,
  );

  /// Card titles, subsections (18px, semibold)
  static TextStyle get h3 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: semiBold,
    height: 1.4,
  );

  /// Small headers (16px, semibold)
  static TextStyle get h4 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: semiBold,
    height: 1.4,
  );

  // ========================================
  // Body Styles
  // ========================================
  
  /// Standard body text (14px, regular)
  static TextStyle get body => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: regular,
    height: 1.5,
  );

  /// Medium weight body text (14px, medium)
  static TextStyle get bodyMedium => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: medium,
    height: 1.5,
  );

  /// Bold body text (14px, bold)
  static TextStyle get bodyBold => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: bold,
    height: 1.5,
  );

  /// Small body text (12px, regular)
  static TextStyle get bodySmall => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: regular,
    height: 1.5,
  );

  // ========================================
  // Special Styles
  // ========================================
  
  /// Captions and labels (11px, medium, wide tracking)
  static TextStyle get caption => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: medium,
    letterSpacing: 0.5,
    height: 1.4,
  );

  /// Extra small text (10px)
  static TextStyle get tiny => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: medium,
    height: 1.4,
  );

  /// Monospace for codes (MRN, registration numbers)
  static TextStyle get mono => const TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    fontWeight: regular,
    height: 1.5,
  );

  /// Button text (14px, bold)
  static TextStyle get button => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: bold,
    height: 1.0,
  );

  /// Small button text (12px, bold)
  static TextStyle get buttonSmall => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: bold,
    height: 1.0,
  );

  // ========================================
  // Stats Display
  // ========================================
  
  /// Large stat numbers (24px, bold)
  static TextStyle get statValue => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: bold,
    height: 1.2,
  );

  /// Stat labels (11px, bold, uppercase style)
  static TextStyle get statLabel => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: bold,
    letterSpacing: 0.3,
    height: 1.4,
  );
}
