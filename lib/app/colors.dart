import 'package:flutter/material.dart';

/// Base 90s retro / vintage color tokens for BalanceFlow.
class AppColors {
  AppColors._();

  // Light Mode Palette
  static const Color creamBackground = Color(0xFFFBF4E4);
  static const Color sandBackground = Color(0xFFF2E5C6);
  static const Color warmIvoryCard = Color(0xFFFFFDF7);
  static const Color buttermilkSurface = Color(0xFFF7ECD4);
  static const Color inkDark = Color(0xFF26211D);
  static const Color taupeText = Color(0xFF6B5E53);

  static const Color tealLight = Color(0xFF2E8B82);
  static const Color tealSoftLight = Color(0xFFD5ECE7);
  static const Color mustardLight = Color(0xFFE5A93B);
  static const Color mustardSoftLight = Color(0xFFFAECC8);
  static const Color coralLight = Color(0xFFE46B54);
  static const Color coralSoftLight = Color(0xFFFBE0DA);

  // Dark Mode Palette (Late-Night Diner / Retro CRT)
  static const Color charcoalBackground = Color(0xFF1A1714);
  static const Color vinylBackground = Color(0xFF12100E);
  static const Color darkCard = Color(0xFF26221D);
  static const Color darkElevated = Color(0xFF322C25);
  static const Color creamInk = Color(0xFFF5ECD7);
  static const Color sandMutedText = Color(0xFFB8AA95);
  static const Color darkBorder = Color(0xFF4F453A);

  static const Color tealDark = Color(0xFF4EB2A7);
  static const Color tealSoftDark = Color(0xFF1E3B37);
  static const Color mustardDark = Color(0xFFECC05B);
  static const Color mustardSoftDark = Color(0xFF3F331B);
  static const Color coralDark = Color(0xFFF0856F);
  static const Color coralSoftDark = Color(0xFF422520);

  // Legacy aliases preserved for compatibility
  static const Color primary = tealLight;
  static const Color secondary = coralLight;
  static const Color accent = mustardLight;
  static const Color background = creamBackground;
  static const Color card = warmIvoryCard;
  static const Color textPrimary = inkDark;
  static const Color textSecondary = taupeText;
  static const Color success = tealLight;
  static const Color error = coralLight;
  static const Color oweColor = coralLight;
  static const Color owedColor = tealLight;
}
