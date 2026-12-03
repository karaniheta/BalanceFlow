import 'package:flutter/material.dart';

import '../colors.dart';

@immutable
class RetroPalette extends ThemeExtension<RetroPalette> {
  final Color background;
  final Color backgroundOuter;
  final Color card;
  final Color cardElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color teal;
  final Color tealSoft;
  final Color mustard;
  final Color mustardSoft;
  final Color coral;
  final Color coralSoft;
  final Color border;
  final Color divider;
  final Color shadow;
  final Color onAccent;
  final double grainOpacity;
  final bool isDark;

  const RetroPalette({
    required this.background,
    required this.backgroundOuter,
    required this.card,
    required this.cardElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.teal,
    required this.tealSoft,
    required this.mustard,
    required this.mustardSoft,
    required this.coral,
    required this.coralSoft,
    required this.border,
    required this.divider,
    required this.shadow,
    required this.onAccent,
    required this.grainOpacity,
    required this.isDark,
  });

  static const light = RetroPalette(
    background: AppColors.creamBackground,
    backgroundOuter: AppColors.sandBackground,
    card: AppColors.warmIvoryCard,
    cardElevated: AppColors.buttermilkSurface,
    textPrimary: AppColors.inkDark,
    textSecondary: AppColors.taupeText,
    teal: AppColors.tealLight,
    tealSoft: AppColors.tealSoftLight,
    mustard: AppColors.mustardLight,
    mustardSoft: AppColors.mustardSoftLight,
    coral: AppColors.coralLight,
    coralSoft: AppColors.coralSoftLight,
    border: Color(0xFF332B24),
    divider: Color(0xFFDFD2B7),
    shadow: Color(0x2226211D),
    onAccent: Color(0xFFFFFDF7),
    grainOpacity: 0.035,
    isDark: false,
  );

  static const dark = RetroPalette(
    background: AppColors.charcoalBackground,
    backgroundOuter: AppColors.vinylBackground,
    card: AppColors.darkCard,
    cardElevated: AppColors.darkElevated,
    textPrimary: AppColors.creamInk,
    textSecondary: AppColors.sandMutedText,
    teal: AppColors.tealDark,
    tealSoft: AppColors.tealSoftDark,
    mustard: AppColors.mustardDark,
    mustardSoft: AppColors.mustardSoftDark,
    coral: AppColors.coralDark,
    coralSoft: AppColors.coralSoftDark,
    border: AppColors.darkBorder,
    divider: Color(0xFF3E372F),
    shadow: Color(0x5A000000),
    onAccent: Color(0xFF1A1714),
    grainOpacity: 0.045,
    isDark: true,
  );

  @override
  RetroPalette copyWith({
    Color? background,
    Color? backgroundOuter,
    Color? card,
    Color? cardElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? teal,
    Color? tealSoft,
    Color? mustard,
    Color? mustardSoft,
    Color? coral,
    Color? coralSoft,
    Color? border,
    Color? divider,
    Color? shadow,
    Color? onAccent,
    double? grainOpacity,
    bool? isDark,
  }) {
    return RetroPalette(
      background: background ?? this.background,
      backgroundOuter: backgroundOuter ?? this.backgroundOuter,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      teal: teal ?? this.teal,
      tealSoft: tealSoft ?? this.tealSoft,
      mustard: mustard ?? this.mustard,
      mustardSoft: mustardSoft ?? this.mustardSoft,
      coral: coral ?? this.coral,
      coralSoft: coralSoft ?? this.coralSoft,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
      onAccent: onAccent ?? this.onAccent,
      grainOpacity: grainOpacity ?? this.grainOpacity,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  RetroPalette lerp(ThemeExtension<RetroPalette>? other, double t) {
    if (other is! RetroPalette) return this;
    return RetroPalette(
      background: Color.lerp(background, other.background, t)!,
      backgroundOuter: Color.lerp(backgroundOuter, other.backgroundOuter, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealSoft: Color.lerp(tealSoft, other.tealSoft, t)!,
      mustard: Color.lerp(mustard, other.mustard, t)!,
      mustardSoft: Color.lerp(mustardSoft, other.mustardSoft, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      coralSoft: Color.lerp(coralSoft, other.coralSoft, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      grainOpacity: (grainOpacity + (other.grainOpacity - grainOpacity) * t),
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension RetroThemeContext on BuildContext {
  RetroPalette get retro =>
      Theme.of(this).extension<RetroPalette>() ?? RetroPalette.light;
}

class RetroTheme {
  RetroTheme._();

  static ThemeData light() => _buildTheme(RetroPalette.light, Brightness.light);

  static ThemeData dark() => _buildTheme(RetroPalette.dark, Brightness.dark);

  static ThemeData _buildTheme(RetroPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.teal,
      onPrimary: palette.onAccent,
      secondary: palette.mustard,
      onSecondary: AppColors.inkDark,
      tertiary: palette.coral,
      onTertiary: palette.onAccent,
      error: palette.coral,
      onError: palette.onAccent,
      surface: palette.card,
      onSurface: palette.textPrimary,
      surfaceContainerHighest: palette.cardElevated,
      outline: palette.border,
    );

    final baseText = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseText
        .copyWith(
          displaySmall: baseText.displaySmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.6,
            color: palette.textPrimary,
          ),
          headlineMedium: baseText.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            color: palette.textPrimary,
          ),
          headlineSmall: baseText.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: palette.textPrimary,
          ),
          titleLarge: baseText.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: palette.textPrimary,
          ),
          titleMedium: baseText.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
          bodyLarge: baseText.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
            color: palette.textPrimary,
          ),
          bodyMedium: baseText.bodyMedium?.copyWith(
            color: palette.textSecondary,
          ),
          labelLarge: baseText.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        )
        .apply(
          bodyColor: palette.textPrimary,
          displayColor: palette.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.card,
      dividerColor: palette.divider,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: palette.cardElevated,
        foregroundColor: palette.textPrimary,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border, width: 1.5),
        ),
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.2,
        ),
        contentTextStyle: TextStyle(
          color: palette.textSecondary,
          fontSize: 15,
          height: 1.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.teal,
          foregroundColor: palette.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.border, width: 1.5),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.teal,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.mustard,
        foregroundColor: AppColors.inkDark,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.border, width: 1.6),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        labelStyle: TextStyle(
          color: palette.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(
          color: palette.textSecondary.withValues(alpha: 0.8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: palette.border.withValues(alpha: 0.55),
            width: 1.4,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.teal, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.coral, width: 1.6),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.coral, width: 2.0),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border, width: 1.4),
        ),
      ),
    );
  }
}
