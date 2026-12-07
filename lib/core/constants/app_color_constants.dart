import 'package:flutter/material.dart';

/// Centralized color constants for NAIYO.
abstract final class AppColorConstants {
  // Base & neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color whiteGlass = Color(0x0FFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
  static const Color shadowLight = Color(0x08000000);
  static const Color shadowMedium = Color(0x24000000);

  // Core Material theme & brand tokens
  static const Color primary = Color(0xFFE75A5A);
  static const Color secondaryContainer = Color(0xFFFDECEC);
  static const Color surface = Color(0xFFF8F9FA);
  static const Color background = surface;
  static const Color cardSurface = white;
  static const Color accent = Color(0xFFC9973B);
  static const Color accentSoft = secondaryContainer;
  static const Color textPrimary = Color(0xFF1A1A1E);
  static const Color textSecondary = Color(0xFF6B6E75);
  static const Color border = Color(0xFFE5E2DC);
  static const Color success = Color(0xFF1E8E5A);
  static const Color warning = Color(0xFFD9822B);
  static const Color error = Color(0xFFD14343);

  // Warm editorial palette
  static const Color sandBackground = Color(0xFFF1DFCA);
  static const Color espresso = Color(0xFF332018);
  static const Color mutedBrown = Color(0xFF7D6B5D);
  static const Color creamBadge = Color(0xFFF6EBDE);
  static const Color verifiedGreen = Color(0xFF2C7A5B);
  static const Color verifiedBg = Color(0xFFE7F4EE);
  static const Color dividerWarm = Color(0xFFEFE7DD);
  static const Color dividerSand = Color(0xFFE4D2BD);
  static const Color warmBeige = Color(0xFFE7DDD5);
  static const Color barRegular = Color(0xFFDFD0C2);
}
