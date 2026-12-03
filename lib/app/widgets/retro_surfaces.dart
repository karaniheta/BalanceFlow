import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/retro_theme.dart';
import '../theme/theme_cubit.dart';
import 'retro_illustrations.dart';

/// Paints a subtle 90s paper grain texture + faint geometric dot grid.
class RetroBackdrop extends StatelessWidget {
  final Widget child;
  final bool showPattern;

  const RetroBackdrop({
    super.key,
    required this.child,
    this.showPattern = true,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: retro.background),
        ),
        if (showPattern)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RetroGrainAndPatternPainter(retro: retro),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _RetroGrainAndPatternPainter extends CustomPainter {
  final RetroPalette retro;

  const _RetroGrainAndPatternPainter({required this.retro});

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle 90s offset dot grid
    final dotPaint = Paint()
      ..color = retro.textSecondary.withValues(alpha: retro.isDark ? 0.08 : 0.07)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    for (double y = 12; y < size.height; y += spacing) {
      final offsetRow = ((y ~/ spacing).isOdd) ? spacing * 0.5 : 0.0;
      for (double x = 12 + offsetRow; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    // Deterministic subtle vintage grain speckles
    final rng = math.Random(1994);
    final grainDark = Paint()
      ..color = retro.textPrimary.withValues(alpha: retro.grainOpacity);
    final grainLight = Paint()
      ..color = retro.card.withValues(alpha: retro.grainOpacity * 1.1);

    final count = ((size.width * size.height) / 1400).clamp(180, 900).toInt();
    for (var i = 0; i < count; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final r = 0.55 + rng.nextDouble() * 0.7;
      canvas.drawCircle(Offset(dx, dy), r, i.isEven ? grainDark : grainLight);
    }
  }

  @override
  bool shouldRepaint(covariant _RetroGrainAndPatternPainter oldDelegate) {
    return oldDelegate.retro != retro;
  }
}

/// Responsive centered container for web/tablet while filling mobile cleanly.
class RetroResponsiveFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const RetroResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = 640,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > maxWidth + 32;
        if (!isWide) return child;
        return ColoredBox(
          color: retro.backgroundOuter,
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              margin: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: retro.background,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: retro.border, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: retro.shadow,
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Rounded 90s retro card with crisp vintage border and soft layered shadow.
class RetroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final bool showOffsetShadow;

  const RetroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color,
    this.borderColor,
    this.radius = 18,
    this.onTap,
    this.showOffsetShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final bgColor = color ?? retro.card;
    final outlineColor = borderColor ?? retro.border.withValues(alpha: 0.78);

    final decoration = BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: outlineColor, width: 1.5),
      boxShadow: showOffsetShadow
          ? [
              BoxShadow(
                color: retro.shadow,
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: retro.border.withValues(alpha: retro.isDark ? 0.35 : 0.14),
                blurRadius: 0,
                offset: const Offset(3, 3),
              ),
            ]
          : null,
    );

    if (onTap == null) {
      return Container(
        margin: margin,
        padding: padding,
        decoration: decoration,
        child: child,
      );
    }

    return Container(
      margin: margin,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}

class RetroPillBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;

  const RetroPillBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final bg = backgroundColor ?? retro.mustardSoft;
    final fg = foregroundColor ?? retro.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: retro.border.withValues(alpha: 0.7),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class RetroSectionHeader extends StatelessWidget {
  final String title;
  final String? badge;
  final Widget? trailing;

  const RetroSectionHeader({
    super.key,
    required this.title,
    this.badge,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: retro.mustard,
              shape: BoxShape.circle,
              border: Border.all(color: retro.border, width: 1.2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: retro.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  RetroPillBadge(
                    label: badge!,
                    backgroundColor: retro.tealSoft,
                    foregroundColor: retro.teal,
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class RetroEmptyState extends StatelessWidget {
  final RetroIllustrationKind kind;
  final String title;
  final String subtitle;

  const RetroEmptyState({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      color: retro.card,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroIllustration(kind: kind, size: 96),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: retro.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: retro.textSecondary,
              fontSize: 13.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class RetroAvatar extends StatelessWidget {
  final String initials;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const RetroAvatar({
    super.key,
    required this.initials,
    this.radius = 22,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: backgroundColor ?? retro.tealSoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: retro.border.withValues(alpha: 0.78),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: foregroundColor ?? retro.teal,
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Compact Light / Dark retro pill toggle button for app bars & headers.
class ThemeToggleButton extends StatelessWidget {
  final bool compact;

  const ThemeToggleButton({super.key, this.compact = true});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final cubit = _maybeThemeCubit(context);
    final isDark = retro.isDark;

    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Material(
          color: isDark ? retro.mustardSoft : retro.card,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: cubit == null ? null : () => cubit.toggleTheme(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: retro.border, width: 1.4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    size: 16,
                    color: isDark ? retro.mustard : retro.textPrimary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isDark ? 'DAY' : 'NIGHT',
                    style: TextStyle(
                      color: retro.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Switch.adaptive(
      value: isDark,
      activeTrackColor: retro.teal,
      activeThumbColor: retro.mustard,
      onChanged: cubit == null
          ? null
          : (value) => cubit.setThemeMode(
                value ? ThemeMode.dark : ThemeMode.light,
              ),
    );
  }

  ThemeCubit? _maybeThemeCubit(BuildContext context) {
    try {
      return context.read<ThemeCubit>();
    } catch (_) {
      return null;
    }
  }
}
