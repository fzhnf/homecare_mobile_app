import 'package:flutter/material.dart';

/// App color palette matching the web application's OKLCH color system.
/// Colors are translated from CSS variables in resources/css/app.css
class AppColors {
  AppColors._();

  // ========================================
  // Primary Colors - Hospital Blue
  // ========================================
  static const Color primary = Color(0xFF0C528D);
  static const Color primaryForeground = Color(0xFFFFFFFF);

  // ========================================
  // Secondary Colors - Brand Green
  // ========================================
  static const Color secondary = Color(0xFF8FCF3A);
  static const Color secondaryForeground = Color(0xFF000000);

  // ========================================
  // Accent Colors
  // ========================================
  static const Color accent = Color(0xFF7C9CD4);
  static const Color accentForeground = Color(0xFF000000);

  // ========================================
  // Destructive (Error/Delete)
  // ========================================
  static const Color destructive = Color(0xFFEF4444);
  static const Color destructiveForeground = Color(0xFFFFFFFF);

  // ========================================
  // Background & Surface Colors
  // ========================================
  static const Color background = Color(0xFFF8FAFC);
  static const Color foreground = Color(0xFF1E293B);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardForeground = Color(0xFF1E293B);

  // ========================================
  // Muted Colors
  // ========================================
  static const Color muted = Color(0xFFE2E8F0);
  static const Color mutedForeground = Color(0xFF64748B);

  // ========================================
  // Border & Input
  // ========================================
  static const Color border = Color(0xFFCBD5E1);
  static const Color input = Color(0xFFCBD5E1);
  static const Color ring = Color(0xFF7C9CD4);

  // ========================================
  // Chart Colors (matching web recharts)
  // ========================================
  static const Color chart1 = Color(0xFFE97A7A); // Pinkish red
  static const Color chart2 = Color(0xFF7CC4D2); // Cyan blue
  static const Color chart3 = Color(0xFFE8E85C); // Yellow
  static const Color chart4 = Color(0xFFD97AB5); // Pink purple
  static const Color chart5 = Color(0xFF6FCF90); // Green

  // ========================================
  // Status Colors
  // ========================================
  static const Color statusPending = Color(0xFFFBBF24); // Amber
  static const Color statusSuccess = Color(0xFF10B981); // Emerald
  static const Color statusError = Color(0xFFEF4444); // Red
  static const Color statusInfo = Color(0xFF3B82F6); // Blue

  // ========================================
  // Special/Brand Colors (used in dashboard)
  // ========================================
  static const Color hospitalBlue = Color(0xFF0C528D);
  static const Color hospitalGreen = Color(0xFF8FCF3A);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color amber = Color(0xFFF59E0B);
  static const Color orange = Color(0xFFF97316);

  // ========================================
  // Gradient Helpers
  // ========================================
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
  );

  static const LinearGradient amberGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBBF24), Color(0xFFF97316)],
  );
}

/// Dark theme colors
class AppColorsDark {
  AppColorsDark._();

  static const Color background = Color(0xFF1E1E2E);
  static const Color foreground = Color(0xFFE2E8F0);
  static const Color card = Color(0xFF2D2D3D);
  static const Color cardForeground = Color(0xFFE2E8F0);
  static const Color primary = Color(0xFFD97AB5);
  static const Color primaryForeground = Color(0xFF000000);
  static const Color secondary = Color(0xFF6FCF90);
  static const Color secondaryForeground = Color(0xFF000000);
  static const Color muted = Color(0xFF3D3D4D);
  static const Color mutedForeground = Color(0xFFA1A1AA);
  static const Color border = Color(0xFF3D3D4D);
  static const Color input = Color(0xFF3D3D4D);
  static const Color accent = Color(0xFF7CC4D2);
  static const Color accentForeground = Color(0xFF000000);
}
