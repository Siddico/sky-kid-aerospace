import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Custom vector emblem for SKYKID: sleek angled telescope silhouette + 4-point star.
class SkykidLogoMark extends StatelessWidget {
  const SkykidLogoMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.accent.withValues(alpha: 0.28),
            c.backgroundOrbA.withValues(alpha: 0.22),
          ],
        ),
        border: Border.all(
          color: c.accent.withValues(alpha: 0.55),
          width: 1.1,
        ),
      ),
      child: CustomPaint(
        painter: _SkykidLogoPainter(
          tubeColor: c.textPrimary,
          accentColor: c.accent,
          starColor: c.starGold,
        ),
      ),
    );
  }
}

class _SkykidLogoPainter extends CustomPainter {
  _SkykidLogoPainter({
    required this.tubeColor,
    required this.accentColor,
    required this.starColor,
  });

  final Color tubeColor;
  final Color accentColor;
  final Color starColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle orbit arc
    final arcPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.54),
        width: w * 0.72,
        height: h * 0.72,
      ),
      math.pi * 0.85,
      math.pi * 1.15,
      false,
      arcPaint,
    );

    // Telescope optical tube angled up-right
    canvas.save();
    canvas.translate(w * 0.46, h * 0.54);
    canvas.rotate(-0.62);

    final tubePaint = Paint()
      ..color = tubeColor
      ..style = PaintingStyle.fill;
    final lensPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Main barrel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.46, height: h * 0.14),
        Radius.circular(h * 0.04),
      ),
      tubePaint,
    );
    // Front dew shield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.22, 0),
          width: w * 0.12,
          height: h * 0.17,
        ),
        Radius.circular(h * 0.03),
      ),
      lensPaint,
    );
    canvas.restore();

    // Tripod legs
    final legPaint = Paint()
      ..color = tubeColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.46, h * 0.58), Offset(w * 0.34, h * 0.79), legPaint);
    canvas.drawLine(Offset(w * 0.46, h * 0.58), Offset(w * 0.58, h * 0.79), legPaint);

    // 4-point star in top-right (poster gold accent)
    final sx = w * 0.74;
    final sy = h * 0.26;
    final rOuter = w * 0.11;
    final rInner = w * 0.035;
    final starPath = Path()
      ..moveTo(sx, sy - rOuter)
      ..lineTo(sx + rInner, sy - rInner)
      ..lineTo(sx + rOuter, sy)
      ..lineTo(sx + rInner, sy + rInner)
      ..lineTo(sx, sy + rOuter)
      ..lineTo(sx - rInner, sy + rInner)
      ..lineTo(sx - rOuter, sy)
      ..lineTo(sx - rInner, sy - rInner)
      ..close();
    canvas.drawPath(starPath, Paint()..color = starColor);
  }

  @override
  bool shouldRepaint(covariant _SkykidLogoPainter oldDelegate) {
    return oldDelegate.tubeColor != tubeColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.starColor != starColor;
  }
}
