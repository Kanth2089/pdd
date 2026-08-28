import 'package:flutter/material.dart';

class AppColors {
  // === PRIMARY PALETTE: Navy Blue + Electric Blue ===
  static const Color primary = Color(0xFF3B82F6);      // Electric Blue
  static const Color primaryDark = Color(0xFF2563EB);  // Deep Blue (pressed)
  static const Color secondary = Color(0xFF06B6D4);    // Cyan Accent
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // === BACKGROUNDS — Deep Navy ===
  static const Color background = Color(0xFF0A1628);   // Void Navy
  static const Color bg1       = Color(0xFF0F2035);    // Surface 1
  static const Color surface   = Color(0xFF142744);    // Card Surface
  static const Color surface2  = Color(0xFF1A3050);    // Elevated Surface
  static const Color surfaceHover = Color(0xFF1F3860); // Hover State

  // === BORDERS ===
  static const Color border      = Color(0xFF1E3A5F);  // Subtle border
  static const Color borderStrong= Color(0xFF2A4D7A);  // Strong border

  // === TEXT — Full contrast on navy ===
  static const Color textPrimary   = Color(0xFFF0F6FF); // Bright white-blue
  static const Color textSecondary = Color(0xFF8BA7CC);  // Muted blue-gray
  static const Color textMuted     = Color(0xFF4D6B8A);  // Disabled/placeholder

  // === STATUS COLORS ===
  static const Color success   = Color(0xFF10B981); // Emerald
  static const Color successBg = Color(0x2010B981);
  static const Color warning   = Color(0xFFF59E0B); // Amber
  static const Color warningBg = Color(0x20F59E0B);
  static const Color error     = Color(0xFFEF4444); // Red
  static const Color errorBg   = Color(0x20EF4444);
  static const Color info      = Color(0xFF3B82F6); // Blue

  // === TINTED ACCENTS ===
  static const Color blueBg    = Color(0x263B82F6);
  static const Color blue      = Color(0xFF3B82F6);
  static const Color cyanBg    = Color(0x2006B6D4);
  static const Color cyan      = Color(0xFF06B6D4);
  static const Color greenBg   = Color(0x2610B981);
  static const Color green     = Color(0xFF10B981);
  static const Color amberBg   = Color(0x26F59E0B);
  static const Color amber     = Color(0xFFF59E0B);
  static const Color purpleBg  = Color(0x266366F1);
  static const Color purple    = Color(0xFF6366F1);

  // === NAVIGATION ===
  static const Color navBg     = Color(0xFF0D1F3A);
  static const Color navBorder = Color(0xFF1E3A5F);

  // === LEGACY ALIASES (for backward compatibility) ===
  static const Color cardBg        = surface;
  static const Color glassBg       = surface;
  static const Color glassBorder   = border;
  static const Color primaryLight  = blueBg;
  static const Color accentGreen   = green;
  static const Color accentOrange  = amber;
  static const Color accentPurple  = purple;
  static const Color accentBlue    = blue;
  static const Color textGreen     = green;
  static const Color textBlue      = blue;
  static const Color textOrange    = amber;
}
