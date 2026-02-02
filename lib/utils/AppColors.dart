import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (Emerald-based green - matching Angular frontend)
  static const Color primary50 = Color(0xFFECFDF5);
  static const Color primary100 = Color(0xFFD1FAE5);
  static const Color primary200 = Color(0xFFA7F3D0);
  static const Color primary300 = Color(0xFF6EE7B7);
  static const Color primary400 = Color(0xFF34D399);
  static const Color primary500 = Color(0xFF10B981);
  static const Color primary600 = Color(0xFF059669);
  static const Color primary700 = Color(0xFF047857);
  static const Color primary800 = Color(0xFF065F46);
  static const Color primary900 = Color(0xFF064E3B);

  // Secondary Colors (Slate-based grays)
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Surface Colors (Neutral)
  static const Color surface50 = Color(0xFFFAFAFA);
  static const Color surface100 = Color(0xFFF5F5F5);
  static const Color surface200 = Color(0xFFE5E5E5);
  static const Color surface300 = Color(0xFFD4D4D4);
  static const Color surface400 = Color(0xFFA3A3A3);
  static const Color surface500 = Color(0xFF737373);

  // Error Colors (Red)
  static const Color error50 = Color(0xFFFEF2F2);
  static const Color error100 = Color(0xFFFEE2E2);
  static const Color error500 = Color(0xFFEF4444);
  static const Color error600 = Color(0xFFDC2626);
  static const Color error700 = Color(0xFFB91C1C);

  // Success Colors (Green - same as primary)
  static const Color success500 = primary500;
  static const Color success600 = primary600;

  // Warning Colors (Amber)
  static const Color warning50 = Color(0xFFFFFBEB);
  static const Color warning500 = Color(0xFFF59E0B);
  static const Color warning600 = Color(0xFFD97706);

  // Legacy colors (for backwards compatibility)
  static const Color primaryColor = primary500;
  static const Color primaryColor2 = primary700;
  static const Color bottomColor2 = primary400;
  static const Color white2 = surface100;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color black_light = slate800;

  // Background colors
  static const Color scaffold_background = slate50;
  static const Color scaffold_background_dark = slate900;
  static const Color scaffold_background_light = slate100;
  static const Color pholder_background = slate100;
  static const Color drawer_background = slate900;

  // UI Element colors
  static const Color button_color = primary500;
  static const Color Box_width_color = slate300;
  static const Color Bottom_bar_color = slate800;
  static const Color text_color = slate600;
  static const Color text_color_light = slate400;
  static const Color play_button_border = primary600;
  static const Color Box_back_color = slate800;
  static const Color plan_details_background = slate600;
  static const Color advertisement_color = slate700;

  // Disabled states
  static const Color steeprDisableColor = slate200;
  static const Color steeprDisableTextColor = slate400;

  // Card and border colors
  static const Color cardBackground = Colors.white;
  static const Color cardBorder = slate200;
  static const Color divider = slate200;

  // Text colors
  static const Color textPrimary = slate900;
  static const Color textSecondary = slate600;
  static const Color textTertiary = slate400;
  static const Color textOnPrimary = Colors.white;

  // Interactive states
  static const Color hoverBackground = slate100;
  static const Color pressedBackground = slate200;
  static const Color focusRing = primary500;

  // Avatar placeholder
  static const Color avatarBackground = slate200;
  static const Color avatarText = slate600;
}
