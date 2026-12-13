import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/celestial_target.dart';

/// Premium custom-drawn vector icon for each celestial target.
class CelestialTargetIcon extends StatelessWidget {
  const CelestialTargetIcon({
    super.key,
    required this.target,
    this.size = 42,
    this.dimmed = false,
  });

  final CelestialTarget target;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Opacity(
      opacity: dimmed ? 0.45 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.30),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c.glassFillStrong,
              c.background.withValues(alpha: 0.45),
            ],
          ),
          border: Border.all(color: c.glassBorder),
        ),
        child: CustomPaint(
          painter: _CelestialIconPainter(
            targetId: target.id,
            category: target.category,
            colors: c,
          ),
        ),
      ),
    );
  }
}

class _CelestialIconPainter extends CustomPainter {
  _CelestialIconPainter({
    required this.targetId,
    required this.category,
    required this.colors,
  });

  final String targetId;
  final TargetCategory category;
  final SkykidColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;

    if (colors.isNightMode) {
      _paintGeneric(canvas, center, r, colors.accent);
      return;
    }

    switch (targetId) {
      case 'moon':
        _paintMoon(canvas, center, r);
      case 'saturn':
        _paintSaturn(canvas, center, r);
      case 'jupiter':
        _paintJupiter(canvas, center, r);
      case 'mars':
        _paintMars(canvas, center, r);
      case 'venus':
        _paintVenus(canvas, center, r);
      case 'm31':
        _paintGalaxy(canvas, center, r);
      case 'm42':
      case 'm57':
        _paintNebula(canvas, center, r);
      case 'm45':
        _paintCluster(canvas, center, r);
      default:
        if (category == TargetCategory.stars) {
          final starColor = targetId == 'betelgeuse'
              ? const Color(0xFFFB923C)
              : targetId == 'polaris'
                  ? const Color(0xFFFDE047)
                  : const Color(0xFF93C5FD);
          _paintStar(canvas, center, r * 1.15, starColor);
        } else {
          _paintGeneric(canvas, center, r, colors.accent);
        }
    }
  }

  void _paintMoon(Canvas canvas, Offset c, double r) {
    // Soft halo
    canvas.drawCircle(
      c,
      r * 1.35,
      Paint()..color = const Color(0xFFE2E8F0).withValues(alpha: 0.14),
    );
    // Crescent via path difference
    final moon = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r));
    final cutout = Path()
      ..addOval(Rect.fromCircle(
          center: c + Offset(r * 0.42, -r * 0.25), radius: r * 0.85));
    final crescent = Path.combine(PathOperation.difference, moon, cutout);
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _paintSaturn(Canvas canvas, Offset c, double r) {
    // Back ring
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.42);
    final ringPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.22;
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.95),
      math.pi,
      math.pi,
      false,
      ringPaint,
    );
    canvas.restore();

    // Sphere
    canvas.drawCircle(
      c,
      r * 0.82,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFEF3C7), Color(0xFFD97706)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.82)),
    );

    // Front ring
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.42);
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.95),
      0,
      math.pi,
      false,
      ringPaint,
    );
    canvas.restore();
  }

  void _paintJupiter(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFDE68A),
            Color(0xFFD97706),
            Color(0xFFFef3C7),
            Color(0xFFB45309),
            Color(0xFFFDE68A),
          ],
        ).createShader(rect),
    );
    // Great Red Spot
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(r * 0.25, r * 0.22),
        width: r * 0.44,
        height: r * 0.26,
      ),
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.78),
    );
    canvas.restore();
  }

  void _paintMars(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 0.95,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFCA5A5), Color(0xFFDC2626), Color(0xFF7F1D1D)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _paintVenus(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 0.95,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFEF9C3), Color(0xFFF59E0B)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _paintStar(Canvas canvas, Offset c, double r, Color starColor) {
    canvas.drawCircle(
      c,
      r * 1.1,
      Paint()..color = starColor.withValues(alpha: 0.20),
    );
    final inner = r * 0.24;
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + inner, c.dy - inner)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + inner, c.dy + inner)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - inner, c.dy + inner)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - inner, c.dy - inner)
      ..close();
    canvas.drawPath(p, Paint()..color = starColor);
    canvas.drawCircle(c, r * 0.22, Paint()..color = Colors.white);
  }

  void _paintGalaxy(Canvas canvas, Offset c, double r) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.48);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 2.4, height: r * 0.9),
      Paint()..color = const Color(0xFFA5B4FC).withValues(alpha: 0.35),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 0.52),
      Paint()..color = const Color(0xFFE0E7FF).withValues(alpha: 0.7),
    );
    canvas.drawCircle(Offset.zero, r * 0.25, Paint()..color = Colors.white);
    canvas.restore();
  }

  void _paintNebula(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c - Offset(r * 0.2, 0),
      r * 0.85,
      Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      c + Offset(r * 0.25, r * 0.1),
      r * 0.75,
      Paint()..color = const Color(0xFF60A5FA).withValues(alpha: 0.40),
    );
    canvas.drawCircle(c, r * 0.22, Paint()..color = Colors.white);
  }

  void _paintCluster(Canvas canvas, Offset c, double r) {
    final starP = Paint()..color = const Color(0xFFBAE6FD);
    const pts = [
      Offset(-0.4, -0.3),
      Offset(0.2, -0.45),
      Offset(0.45, 0.1),
      Offset(-0.1, 0.25),
      Offset(-0.45, 0.4),
      Offset(0.15, 0.45),
    ];
    for (final pt in pts) {
      canvas.drawCircle(c + Offset(pt.dx * r, pt.dy * r), 1.9, starP);
    }
  }

  void _paintGeneric(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawCircle(c, r * 0.65, Paint()..color = color.withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(covariant _CelestialIconPainter oldDelegate) {
    return oldDelegate.targetId != targetId || oldDelegate.colors != colors;
  }
}

/// Sleek custom vector icon for the 3D Mount nav tab.
class MountTabIcon extends StatelessWidget {
  const MountTabIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MountTabIconPainter(color)),
    );
  }
}

class _MountTabIconPainter extends CustomPainter {
  _MountTabIconPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Angled telescope tube
    canvas.drawLine(Offset(w * 0.22, h * 0.56), Offset(w * 0.78, h * 0.18), p);
    canvas.drawLine(Offset(w * 0.30, h * 0.64), Offset(w * 0.84, h * 0.28), p);
    // Tripod
    canvas.drawLine(Offset(w * 0.50, h * 0.52), Offset(w * 0.25, h * 0.88), p);
    canvas.drawLine(Offset(w * 0.50, h * 0.52), Offset(w * 0.75, h * 0.88), p);
    canvas.drawCircle(Offset(w * 0.50, h * 0.50), 2.1, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MountTabIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Sleek custom vector icon for the Sky Targets nav tab (4-point star + orbit).
class TargetsTabIcon extends StatelessWidget {
  const TargetsTabIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TargetsTabIconPainter(color)),
    );
  }
}

class _TargetsTabIconPainter extends CustomPainter {
  _TargetsTabIconPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.5, h * 0.5);

    // Subtle orbit ring
    canvas.drawArc(
      Rect.fromCenter(center: c, width: w * 0.84, height: h * 0.84),
      0.3,
      math.pi * 1.45,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // Crisp 4-point star
    final rOut = w * 0.28;
    final rIn = w * 0.09;
    final star = Path()
      ..moveTo(c.dx, c.dy - rOut)
      ..lineTo(c.dx + rIn, c.dy - rIn)
      ..lineTo(c.dx + rOut, c.dy)
      ..lineTo(c.dx + rIn, c.dy + rIn)
      ..lineTo(c.dx, c.dy + rOut)
      ..lineTo(c.dx - rIn, c.dy + rIn)
      ..lineTo(c.dx - rOut, c.dy)
      ..lineTo(c.dx - rIn, c.dy - rIn)
      ..close();
    canvas.drawPath(star, Paint()..color = color);

    // Small companion dot
    canvas.drawCircle(Offset(w * 0.80, h * 0.24), 1.6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TargetsTabIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
