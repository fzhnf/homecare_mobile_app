import 'package:flutter/material.dart';

/// Border radius values matching web's --radius CSS variables.
class AppRadius {
  AppRadius._();

  /// calc(0.5rem - 4px) = 4px
  static const double sm = 4.0;

  /// calc(0.5rem - 2px) = 6px
  static const double md = 6.0;

  /// 0.5rem = 8px (base)
  static const double lg = 8.0;

  /// calc(0.5rem + 4px) = 12px
  static const double xl = 12.0;

  /// For cards (rounded-2xl) = 16px
  static const double xxl = 16.0;

  /// Full round (pills, avatars)
  static const double full = 9999.0;

  // BorderRadius objects for convenience
  static BorderRadius get borderRadiusSm => BorderRadius.circular(sm);
  static BorderRadius get borderRadiusMd => BorderRadius.circular(md);
  static BorderRadius get borderRadiusLg => BorderRadius.circular(lg);
  static BorderRadius get borderRadiusXl => BorderRadius.circular(xl);
  static BorderRadius get borderRadiusXxl => BorderRadius.circular(xxl);
  static BorderRadius get borderRadiusFull => BorderRadius.circular(full);
}

/// Shadow values matching web's shadow system.
class AppShadows {
  AppShadows._();

  /// Extra small shadow
  static const BoxShadow xs = BoxShadow(
    color: Color(0x0D000000), // 5% black
    blurRadius: 3,
    offset: Offset(0, 1),
  );

  /// Small shadow (matching web shadow-sm)
  static List<BoxShadow> get sm => const [
    BoxShadow(
      color: Color(0x1A000000), // 10% black
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: -1,
    ),
  ];

  /// Medium shadow (matching web shadow-md)
  static List<BoxShadow> get md => const [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: -1,
    ),
  ];

  /// Large shadow (matching web shadow-lg)
  static List<BoxShadow> get lg => const [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 6,
      offset: Offset(0, 4),
      spreadRadius: -1,
    ),
  ];

  /// Extra large shadow (matching web shadow-xl)
  static List<BoxShadow> get xl => const [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 10,
      offset: Offset(0, 8),
      spreadRadius: -1,
    ),
  ];

  /// 2XL shadow
  static const BoxShadow xxl = BoxShadow(
    color: Color(0x40000000), // 25% black
    blurRadius: 3,
    offset: Offset(0, 1),
  );

  /// Colored shadow for hover effects (e.g., blue button)
  static BoxShadow coloredShadow(Color color) => BoxShadow(
    color: color.withValues(alpha:0.3),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

/// Spacing constants (matching web's 0.25rem base spacing).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;   // 0.25rem
  static const double sm = 8.0;   // 0.5rem
  static const double md = 12.0;  // 0.75rem
  static const double lg = 16.0;  // 1rem
  static const double xl = 20.0;  // 1.25rem
  static const double xxl = 24.0; // 1.5rem
  static const double xxxl = 32.0; // 2rem

  /// Standard page padding
  static const EdgeInsets pagePadding = EdgeInsets.all(lg);
  
  /// Card content padding (matching web gap-6 = 24px)
  static const EdgeInsets cardPadding = EdgeInsets.all(xxl);
  
  /// Compact card padding
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(lg);
}

/// Duration constants for animations.
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
}
