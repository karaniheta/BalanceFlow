import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/retro_theme.dart';

enum RetroIllustrationKind {
  wallet,
  groups,
  expenses,
  notifications,
  balances,
  settlements,
  activities,
}

class RetroIllustration extends StatelessWidget {
  final RetroIllustrationKind kind;
  final double size;

  const RetroIllustration({
    super.key,
    required this.kind,
    this.size = 110,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RetroIllustrationPainter(kind: kind, retro: retro),
      ),
    );
  }
}

class _RetroIllustrationPainter extends CustomPainter {
  final RetroIllustrationKind kind;
  final RetroPalette retro;

  _RetroIllustrationPainter({required this.kind, required this.retro});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final ink = retro.isDark ? retro.textPrimary : retro.border;

    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, s * 0.026)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shadowPaint = Paint()
      ..color = retro.border.withValues(alpha: retro.isDark ? 0.55 : 0.16)
      ..style = PaintingStyle.fill;

    // Soft retro backdrop blob / sunburst circle
    final haloPaint = Paint()
      ..color = (kind == RetroIllustrationKind.expenses ||
              kind == RetroIllustrationKind.notifications)
          ? retro.coralSoft
          : (kind == RetroIllustrationKind.balances ||
                  kind == RetroIllustrationKind.settlements)
              ? retro.mustardSoft
              : retro.tealSoft
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(s * 0.5, s * 0.52), s * 0.42, haloPaint);

    // Decorative 90s sparkles & dots around the halo
    _drawSparkle(canvas, Offset(s * 0.14, s * 0.24), s * 0.055, retro.mustard);
    _drawSparkle(canvas, Offset(s * 0.86, s * 0.28), s * 0.045, retro.coral);
    canvas.drawCircle(
      Offset(s * 0.82, s * 0.82),
      s * 0.032,
      Paint()..color = retro.teal,
    );
    canvas.drawCircle(
      Offset(s * 0.18, s * 0.78),
      s * 0.026,
      Paint()..color = retro.mustard,
    );

    switch (kind) {
      case RetroIllustrationKind.wallet:
        _paintWallet(canvas, s, outline, shadowPaint);
      case RetroIllustrationKind.groups:
        _paintCassette(canvas, s, outline, shadowPaint);
      case RetroIllustrationKind.expenses:
      case RetroIllustrationKind.notifications:
        _paintReceiptTicket(canvas, s, outline, shadowPaint);
      case RetroIllustrationKind.balances:
      case RetroIllustrationKind.settlements:
        _paintCoinsScale(canvas, s, outline, shadowPaint);
      case RetroIllustrationKind.activities:
        _paintLedgerBook(canvas, s, outline, shadowPaint);
    }
  }

  void _paintWallet(
    Canvas canvas,
    double s,
    Paint outline,
    Paint shadowPaint,
  ) {
    // Protruding retro ticket / bill
    final billRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.28, s * 0.18, s * 0.44, s * 0.30),
      Radius.circular(s * 0.06),
    );
    canvas.save();
    canvas.translate(s * 0.5, s * 0.34);
    canvas.rotate(-0.14);
    canvas.translate(-s * 0.5, -s * 0.34);
    canvas.drawRRect(billRect, Paint()..color = retro.mustard);
    canvas.drawRRect(billRect, outline);
    canvas.restore();

    // Soft offset shadow
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.21, s * 0.36, s * 0.60, s * 0.42),
      Radius.circular(s * 0.10),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    // Main wallet body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.18, s * 0.32, s * 0.60, s * 0.42),
      Radius.circular(s * 0.10),
    );
    canvas.drawRRect(bodyRect, Paint()..color = retro.teal);
    canvas.drawRRect(bodyRect, outline);

    // Clasp strap
    final claspRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.58, s * 0.45, s * 0.24, s * 0.16),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(claspRect, Paint()..color = retro.coral);
    canvas.drawRRect(claspRect, outline);

    // Brass button
    canvas.drawCircle(
      Offset(s * 0.66, s * 0.53),
      s * 0.036,
      Paint()..color = retro.mustard,
    );
    canvas.drawCircle(Offset(s * 0.66, s * 0.53), s * 0.036, outline);

    // Retro coin peeking on bottom-left
    canvas.drawCircle(
      Offset(s * 0.31, s * 0.53),
      s * 0.085,
      Paint()..color = retro.card,
    );
    canvas.drawCircle(Offset(s * 0.31, s * 0.53), s * 0.085, outline);
    canvas.drawCircle(
      Offset(s * 0.31, s * 0.53),
      s * 0.04,
      Paint()..color = retro.mustard,
    );
  }

  void _paintCassette(
    Canvas canvas,
    double s,
    Paint outline,
    Paint shadowPaint,
  ) {
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.19, s * 0.31, s * 0.66, s * 0.44),
      Radius.circular(s * 0.08),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.16, s * 0.28, s * 0.66, s * 0.44),
      Radius.circular(s * 0.08),
    );
    canvas.drawRRect(bodyRect, Paint()..color = retro.teal);
    canvas.drawRRect(bodyRect, outline);

    // Label strip
    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.22, s * 0.34, s * 0.54, s * 0.24),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(labelRect, Paint()..color = retro.mustard);
    canvas.drawRRect(labelRect, outline);

    // Tape window
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.30, s * 0.41, s * 0.38, s * 0.11),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(windowRect, Paint()..color = retro.card);
    canvas.drawRRect(windowRect, outline);

    // Two reels
    canvas.drawCircle(
      Offset(s * 0.38, s * 0.465),
      s * 0.035,
      Paint()..color = retro.coral,
    );
    canvas.drawCircle(Offset(s * 0.38, s * 0.465), s * 0.035, outline);
    canvas.drawCircle(
      Offset(s * 0.60, s * 0.465),
      s * 0.035,
      Paint()..color = retro.coral,
    );
    canvas.drawCircle(Offset(s * 0.60, s * 0.465), s * 0.035, outline);
  }

  void _paintReceiptTicket(
    Canvas canvas,
    double s,
    Paint outline,
    Paint shadowPaint,
  ) {
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.29, s * 0.21, s * 0.46, s * 0.60),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    final ticketRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.26, s * 0.18, s * 0.46, s * 0.60),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(ticketRect, Paint()..color = retro.card);
    canvas.drawRRect(ticketRect, outline);

    // Top coral stamp header
    final stampRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.32, s * 0.25, s * 0.34, s * 0.12),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(stampRect, Paint()..color = retro.coral);
    canvas.drawRRect(stampRect, outline);

    // Ledger lines
    for (var i = 0; i < 3; i++) {
      final y = s * (0.45 + i * 0.09);
      canvas.drawLine(Offset(s * 0.33, y), Offset(s * 0.65, y), outline);
    }
  }

  void _paintCoinsScale(
    Canvas canvas,
    double s,
    Paint outline,
    Paint shadowPaint,
  ) {
    // Two stacked retro coins
    canvas.drawCircle(Offset(s * 0.40, s * 0.56), s * 0.18, shadowPaint);
    canvas.drawCircle(
      Offset(s * 0.38, s * 0.54),
      s * 0.18,
      Paint()..color = retro.mustard,
    );
    canvas.drawCircle(Offset(s * 0.38, s * 0.54), s * 0.18, outline);

    canvas.drawCircle(Offset(s * 0.63, s * 0.43), s * 0.16, shadowPaint);
    canvas.drawCircle(
      Offset(s * 0.61, s * 0.41),
      s * 0.16,
      Paint()..color = retro.teal,
    );
    canvas.drawCircle(Offset(s * 0.61, s * 0.41), s * 0.16, outline);

    canvas.drawCircle(
      Offset(s * 0.61, s * 0.41),
      s * 0.07,
      Paint()..color = retro.card,
    );
    canvas.drawCircle(Offset(s * 0.61, s * 0.41), s * 0.07, outline);
  }

  void _paintLedgerBook(
    Canvas canvas,
    double s,
    Paint outline,
    Paint shadowPaint,
  ) {
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.27, s * 0.22, s * 0.50, s * 0.58),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    final bookRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.24, s * 0.19, s * 0.50, s * 0.58),
      Radius.circular(s * 0.07),
    );
    canvas.drawRRect(bookRect, Paint()..color = retro.mustard);
    canvas.drawRRect(bookRect, outline);

    // Spine strip
    final spineRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.24, s * 0.19, s * 0.11, s * 0.58),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(spineRect, Paint()..color = retro.coral);
    canvas.drawRRect(spineRect, outline);

    // Bookmark badge
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.42, s * 0.30, s * 0.24, s * 0.14),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(badgeRect, Paint()..color = retro.card);
    canvas.drawRRect(badgeRect, outline);
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * 0.2,
        center.dy - radius * 0.2,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.2,
        center.dy + radius * 0.2,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.2,
        center.dy + radius * 0.2,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.2,
        center.dy - radius * 0.2,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RetroIllustrationPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.retro != retro;
  }
}

/// Decorative 90s striped ribbon / ticket accent bar.
class RetroStripeBar extends StatelessWidget {
  final double height;

  const RetroStripeBar({super.key, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Row(
        children: [
          Expanded(flex: 3, child: Container(height: height, color: retro.teal)),
          Expanded(
            flex: 2,
            child: Container(height: height, color: retro.mustard),
          ),
          Expanded(
            flex: 2,
            child: Container(height: height, color: retro.coral),
          ),
        ],
      ),
    );
  }
}
