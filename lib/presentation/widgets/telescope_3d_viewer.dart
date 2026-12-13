import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/celestial_target.dart';
import '../../domain/entities/mount_telemetry.dart';
import '../../domain/services/astronomy_engine.dart';

/// Interactive 3D Alt-Azimuth Smart Telescope visualizer for Skykid.
/// Renders a beveled azimuth turntable, tapered fork mount, 3-leg tripod,
/// and detailed optical tube with depth-sorted 3D shading and touch orbit.
class Telescope3DViewer extends StatefulWidget {
  const Telescope3DViewer({
    super.key,
    required this.azimuthDeg,
    required this.altitudeDeg,
    required this.mountState,
    this.targetName,
    this.targetId,
    this.targetCategory,
    this.targetAzDeg,
    this.targetAltDeg,
    this.height = 330,
  });

  final double azimuthDeg;
  final double altitudeDeg;
  final MountState mountState;
  final String? targetName;
  final String? targetId;
  final TargetCategory? targetCategory;
  final double? targetAzDeg;
  final double? targetAltDeg;
  final double height;

  @override
  State<Telescope3DViewer> createState() => _Telescope3DViewerState();
}

class _Telescope3DViewerState extends State<Telescope3DViewer> {
  static const double _defaultYaw = 0.62;
  static const double _defaultPitch = 0.30;

  double _cameraYaw = _defaultYaw;
  double _cameraPitch = _defaultPitch;

  bool get _isCustomView =>
      (_cameraYaw - _defaultYaw).abs() > 0.02 ||
      (_cameraPitch - _defaultPitch).abs() > 0.02;

  void _resetCamera() {
    setState(() {
      _cameraYaw = _defaultYaw;
      _cameraPitch = _defaultPitch;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final isSlewing = widget.mountState == MountState.slewing;
    final isTracking = widget.mountState == MountState.tracking;
    final radius = BorderRadius.circular(24);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                c.glassFillStrong,
                c.glassFill,
              ],
            ),
            border: Border.all(
              color: isSlewing
                  ? c.warning.withValues(alpha: 0.75)
                  : isTracking
                      ? c.success.withValues(alpha: 0.60)
                      : c.glassBorder,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: c.isDark ? 0.35 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Subtle radial glow behind the telescope
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.05, -0.22),
                      radius: 0.9,
                      colors: [
                        c.accent.withValues(alpha: c.isDark ? 0.14 : 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // 3D Stage Canvas
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (details) {
                    setState(() {
                      _cameraYaw -= details.delta.dx * 0.01;
                      _cameraPitch = (_cameraPitch + details.delta.dy * 0.008)
                          .clamp(-0.12, 1.12);
                    });
                  },
                  child: CustomPaint(
                    painter: _Skykid3DPainter(
                      azimuthDeg: widget.azimuthDeg,
                      altitudeDeg: widget.altitudeDeg,
                      targetName: widget.targetName,
                      targetId: widget.targetId,
                      targetCategory: widget.targetCategory,
                      targetAzDeg: widget.targetAzDeg,
                      targetAltDeg: widget.targetAltDeg,
                      mountState: widget.mountState,
                      cameraYaw: _cameraYaw,
                      cameraPitch: _cameraPitch,
                      colors: c,
                    ),
                  ),
                ),
              ),

              // Top-left Glass Telemetry HUD
              Positioned(
                top: 12,
                left: 12,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.glassFillStrong.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.glassBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HudRow(
                          label: 'AZIMUTH',
                          value:
                              '${AstronomyEngine.formatDeg(widget.azimuthDeg)} ${AstronomyEngine.cardinalDirection(widget.azimuthDeg)}',
                          labelColor: c.accent,
                          valueColor: c.textPrimary,
                        ),
                        const SizedBox(height: 2),
                        _HudRow(
                          label: 'ALTITUDE',
                          value: AstronomyEngine.formatDeg(widget.altitudeDeg),
                          labelColor: c.accent,
                          valueColor: c.textPrimary,
                        ),
                        const SizedBox(height: 2),
                        _HudRow(
                          label: 'TARGET',
                          value: (widget.targetName ?? 'NONE').toUpperCase(),
                          labelColor: isTracking
                              ? c.success
                              : isSlewing
                                  ? c.warning
                                  : c.textSecondary,
                          valueColor: c.textPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Top-right 3D Orbit Hint / Reset Chip
              Positioned(
                top: 12,
                right: 12,
                child: _isCustomView
                    ? Material(
                        color: c.glassFillStrong,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: _resetCamera,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: c.glassBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.threesixty,
                                    size: 14, color: c.accent),
                                const SizedBox(width: 4),
                                Text(
                                  'Reset 3D',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.glassFillStrong.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: c.glassBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app_outlined,
                                  size: 12, color: c.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                'Orbit 3D',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudRow extends StatelessWidget {
  const _HudRow({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label  ',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: labelColor,
          ),
        ),
        Text(
          value,
          style: AppTheme.tabular.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _V3 {
  const _V3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  _V3 operator +(_V3 o) => _V3(x + o.x, y + o.y, z + o.z);
  _V3 operator -(_V3 o) => _V3(x - o.x, y - o.y, z - o.z);

  double dot(_V3 o) => x * o.x + y * o.y + z * o.z;

  _V3 cross(_V3 o) => _V3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  _V3 normalized() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len < 1e-8) return const _V3(0, 1, 0);
    return _V3(x / len, y / len, z / len);
  }
}

class _RenderPoly {
  _RenderPoly({
    required this.points,
    required this.depth,
    required this.fill,
    this.stroke,
    this.strokeWidth = 0.7,
  });

  final List<Offset> points;
  final double depth;
  final Color fill;
  final Color? stroke;
  final double strokeWidth;
}

class _Skykid3DPainter extends CustomPainter {
  _Skykid3DPainter({
    required this.azimuthDeg,
    required this.altitudeDeg,
    required this.targetName,
    required this.targetId,
    required this.targetCategory,
    required this.targetAzDeg,
    required this.targetAltDeg,
    required this.mountState,
    required this.cameraYaw,
    required this.cameraPitch,
    required this.colors,
  });

  final double azimuthDeg;
  final double altitudeDeg;
  final String? targetName;
  final String? targetId;
  final TargetCategory? targetCategory;
  final double? targetAzDeg;
  final double? targetAltDeg;
  final MountState mountState;
  final double cameraYaw;
  final double cameraPitch;
  final SkykidColors colors;

  static const _lightDir = _V3(0.45, 0.84, 0.35);

  _V3 _toCamera(_V3 p) {
    final cy = math.cos(cameraYaw);
    final sy = math.sin(cameraYaw);
    final x1 = p.x * cy - p.z * sy;
    final z1 = p.x * sy + p.z * cy;
    final y1 = p.y;

    final cp = math.cos(cameraPitch);
    final sp = math.sin(cameraPitch);
    final y2 = y1 * cp - z1 * sp;
    final z2 = y1 * sp + z1 * cp;

    return _V3(x1, y2, z2);
  }

  Offset _project(_V3 cam, Size size) {
    const fov = 4.3;
    final dist = (5.4 - cam.z).clamp(1.2, 20.0);
    final scale = math.min(size.width, size.height) * 0.43 * (fov / dist);
    return Offset(
      size.width * 0.53 + cam.x * scale,
      size.height * 0.56 - cam.y * scale,
    );
  }

  _V3 _rotAz(_V3 p, double azRad) {
    final c = math.cos(azRad);
    final s = math.sin(azRad);
    return _V3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
  }

  _V3 _rotAltAz(_V3 p, double altRad, double azRad, double pivotY) {
    final ca = math.cos(altRad);
    final sa = math.sin(altRad);
    final yAlt = p.y * ca + p.z * sa;
    final zAlt = -p.y * sa + p.z * ca;
    return _rotAz(_V3(p.x, yAlt + pivotY, zAlt), azRad);
  }

  void _addCylinder({
    required List<_RenderPoly> polys,
    required Size size,
    required _V3 Function(_V3 local) transform,
    required double radiusFront,
    required double radiusBack,
    required double zStart,
    required double zEnd,
    required int segments,
    required Color baseColor,
    Color? capFrontColor,
    Color? capBackColor,
    Color? edgeStroke,
  }) {
    final lightN = _lightDir.normalized();
    final frontRing = <_V3>[];
    final backRing = <_V3>[];

    for (var i = 0; i < segments; i++) {
      final theta = (i / segments) * 2 * math.pi;
      final ct = math.cos(theta);
      final st = math.sin(theta);
      frontRing.add(transform(_V3(ct * radiusFront, st * radiusFront, zEnd)));
      backRing.add(transform(_V3(ct * radiusBack, st * radiusBack, zStart)));
    }

    for (var i = 0; i < segments; i++) {
      final next = (i + 1) % segments;
      final p0 = backRing[i];
      final p1 = backRing[next];
      final p2 = frontRing[next];
      final p3 = frontRing[i];

      final c0 = _toCamera(p0);
      final c1 = _toCamera(p1);
      final c2 = _toCamera(p2);
      final c3 = _toCamera(p3);

      final n = (p1 - p0).cross(p3 - p0).normalized();
      final diff = (n.dot(lightN) * 0.5 + 0.5).clamp(0.22, 1.0);
      final shadowBase = colors.isDark ? colors.background : const Color(0xFF94A3B8);
      final shaded = Color.lerp(shadowBase, baseColor, 0.42 + 0.58 * diff)!;

      polys.add(
        _RenderPoly(
          points: [
            _project(c0, size),
            _project(c1, size),
            _project(c2, size),
            _project(c3, size),
          ],
          depth: (c0.z + c1.z + c2.z + c3.z) * 0.25,
          fill: shaded,
          stroke: edgeStroke ?? shaded.withValues(alpha: 0.35),
          strokeWidth: 0.55,
        ),
      );
    }

    if (capFrontColor != null) {
      final camPts = frontRing.map(_toCamera).toList();
      final avgD = camPts.fold<double>(0.0, (a, b) => a + b.z) / camPts.length;
      polys.add(
        _RenderPoly(
          points: camPts.map((p) => _project(p, size)).toList(),
          depth: avgD + 0.002,
          fill: capFrontColor,
          stroke: colors.glassBorder,
          strokeWidth: 1.0,
        ),
      );
    }

    if (capBackColor != null) {
      final camPts = backRing.map(_toCamera).toList();
      final avgD = camPts.fold<double>(0.0, (a, b) => a + b.z) / camPts.length;
      polys.add(
        _RenderPoly(
          points: camPts.map((p) => _project(p, size)).toList(),
          depth: avgD - 0.002,
          fill: capBackColor,
          stroke: colors.glassBorder,
          strokeWidth: 0.9,
        ),
      );
    }
  }

  void _addBox({
    required List<_RenderPoly> polys,
    required Size size,
    required _V3 Function(_V3 local) transform,
    required double minX,
    required double maxX,
    required double minY,
    required double maxY,
    required double minZ,
    required double maxZ,
    required Color baseColor,
  }) {
    final v = [
      transform(_V3(minX, minY, minZ)),
      transform(_V3(maxX, minY, minZ)),
      transform(_V3(maxX, maxY, minZ)),
      transform(_V3(minX, maxY, minZ)),
      transform(_V3(minX, minY, maxZ)),
      transform(_V3(maxX, minY, maxZ)),
      transform(_V3(maxX, maxY, maxZ)),
      transform(_V3(minX, maxY, maxZ)),
    ];
    const faces = [
      [0, 1, 2, 3],
      [4, 5, 6, 7],
      [0, 4, 7, 3],
      [1, 5, 6, 2],
      [3, 2, 6, 7],
      [0, 1, 5, 4],
    ];
    final lightN = _lightDir.normalized();
    final shadowBase = colors.isDark ? colors.background : const Color(0xFF94A3B8);

    for (final f in faces) {
      final p0 = v[f[0]];
      final p1 = v[f[1]];
      final p2 = v[f[2]];
      final p3 = v[f[3]];
      final c0 = _toCamera(p0);
      final c1 = _toCamera(p1);
      final c2 = _toCamera(p2);
      final c3 = _toCamera(p3);

      final n = (p1 - p0).cross(p3 - p0).normalized();
      final diff = (n.dot(lightN).abs() * 0.5 + 0.5).clamp(0.32, 1.0);
      final fill = Color.lerp(shadowBase, baseColor, 0.42 + 0.58 * diff)!;

      polys.add(
        _RenderPoly(
          points: [
            _project(c0, size),
            _project(c1, size),
            _project(c2, size),
            _project(c3, size),
          ],
          depth: (c0.z + c1.z + c2.z + c3.z) * 0.25,
          fill: fill,
          stroke: colors.glassBorder,
          strokeWidth: 0.7,
        ),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 0. Subtle background stars in dark/night modes
    if (colors.isDark) {
      final starPaint = Paint()
        ..color = colors.textPrimary.withValues(alpha: 0.28);
      const stars = [
        Offset(0.12, 0.18),
        Offset(0.28, 0.11),
        Offset(0.45, 0.08),
        Offset(0.68, 0.14),
        Offset(0.84, 0.22),
        Offset(0.91, 0.40),
        Offset(0.18, 0.42),
        Offset(0.76, 0.31),
        Offset(0.34, 0.27),
      ];
      for (final s in stars) {
        canvas.drawCircle(
          Offset(s.dx * size.width, s.dy * size.height),
          1.2,
          starPaint,
        );
      }
    }

    final azRad = azimuthDeg * math.pi / 180.0;
    final altRad = altitudeDeg * math.pi / 180.0;
    const double groundY = -1.26;
    const double hubY = -0.34;
    const double baseTopY = -0.15;
    const double pivotY = 0.54;

    // 1. Ground Compass Ring & Cardinal Directions
    final ringPaint = Paint()
      ..color = colors.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const ringSteps = 56;
    const ringRadius = 1.38;
    final ringPath = Path();
    for (var i = 0; i <= ringSteps; i++) {
      final a = (i / ringSteps) * 2 * math.pi;
      final pt = _project(
        _toCamera(_V3(math.sin(a) * ringRadius, groundY, math.cos(a) * ringRadius)),
        size,
      );
      if (i == 0) {
        ringPath.moveTo(pt.dx, pt.dy);
      } else {
        ringPath.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(ringPath, ringPaint);

    // Degree tick marks on ground compass ring
    for (var deg = 0; deg < 360; deg += 30) {
      final a = deg * math.pi / 180.0;
      final p1 = _project(
        _toCamera(_V3(math.sin(a) * (ringRadius - 0.05), groundY, math.cos(a) * (ringRadius - 0.05))),
        size,
      );
      final p2 = _project(
        _toCamera(_V3(math.sin(a) * (ringRadius + 0.04), groundY, math.cos(a) * (ringRadius + 0.04))),
        size,
      );
      canvas.drawLine(p1, p2, ringPaint);
    }

    const cardinals = [
      ('N', 0.0),
      ('E', math.pi / 2),
      ('S', math.pi),
      ('W', 3 * math.pi / 2),
    ];
    for (final (label, angle) in cardinals) {
      final pos = _project(
        _toCamera(
          _V3(
            math.sin(angle) * (ringRadius + 0.18),
            groundY,
            math.cos(angle) * (ringRadius + 0.18),
          ),
        ),
        size,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: label == 'N' ? colors.accent : colors.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // 2. Sleek Telescopic Tripod Legs + Center Spreader
    final legPaint = Paint()
      ..color = colors.textSecondary.withValues(alpha: 0.85)
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round;
    final lowerLegPaint = Paint()
      ..color = colors.textSecondary.withValues(alpha: 0.55)
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;
    final strutPaint = Paint()
      ..color = colors.glassBorder
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final spreaderCenter =
        _project(_toCamera(const _V3(0, groundY + 0.42, 0)), size);

    for (var i = 0; i < 3; i++) {
      final a = (i * 2 * math.pi / 3) + 0.35;
      final topLeg = _V3(math.sin(a) * 0.24, hubY - 0.04, math.cos(a) * 0.24);
      final mid = _V3(math.sin(a) * 0.58, groundY + 0.48, math.cos(a) * 0.58);
      final foot = _V3(math.sin(a) * 0.94, groundY, math.cos(a) * 0.94);

      final pTop = _project(_toCamera(topLeg), size);
      final pMid = _project(_toCamera(mid), size);
      final pFoot = _project(_toCamera(foot), size);

      canvas.drawLine(pTop, pMid, legPaint);
      canvas.drawLine(pMid, pFoot, lowerLegPaint);
      canvas.drawLine(spreaderCenter, pMid, strutPaint);
      canvas.drawCircle(pMid, 3.8, Paint()..color = colors.accent.withValues(alpha: 0.6));
      canvas.drawCircle(pFoot, 3.6, Paint()..color = colors.accent);
    }

    // 3. Depth-sorted 3D Geometry
    final polys = <_RenderPoly>[];

    final baseColor = colors.isNightMode
        ? const Color(0xFF4C1320)
        : colors.isDark
            ? const Color(0xFF334155)
            : const Color(0xFFCBD5E1);
    final forkColor = colors.isNightMode
        ? const Color(0xFF701C2F)
        : colors.isDark
            ? const Color(0xFF475569)
            : const Color(0xFF94A3B8);
    final tubeColor = colors.isNightMode
        ? const Color(0xFFD6687A)
        : colors.isDark
            ? const Color(0xFFE2E8F0)
            : const Color(0xFFF8FAFC);
    final ringAccentColor = colors.isNightMode
        ? const Color(0xFF9F2A42)
        : colors.isDark
            ? const Color(0xFF64748B)
            : const Color(0xFF64748B);
    final lensColor = colors.isNightMode
        ? const Color(0xFF3A0C16)
        : const Color(0xFF1E3A8A);

    // 3a. Beveled Azimuth Turntable Base
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAz(_V3(local.x, local.z, local.y), azRad),
      radiusFront: 0.36,
      radiusBack: 0.42,
      zStart: hubY,
      zEnd: baseTopY,
      segments: 20,
      baseColor: baseColor,
      capFrontColor: forkColor,
      capBackColor: baseColor,
      edgeStroke: colors.glassBorder,
    );

    // 3b. U-Fork Yoke Arm (rotates with Azimuth)
    _addBox(
      polys: polys,
      size: size,
      transform: (local) => _rotAz(local, azRad),
      minX: -0.35,
      maxX: -0.26,
      minY: baseTopY,
      maxY: pivotY + 0.08,
      minZ: -0.075,
      maxZ: 0.075,
      baseColor: forkColor,
    );
    _addBox(
      polys: polys,
      size: size,
      transform: (local) => _rotAz(local, azRad),
      minX: 0.26,
      maxX: 0.35,
      minY: baseTopY,
      maxY: pivotY + 0.08,
      minZ: -0.075,
      maxZ: 0.075,
      baseColor: forkColor,
    );
    _addBox(
      polys: polys,
      size: size,
      transform: (local) => _rotAz(local, azRad),
      minX: -0.35,
      maxX: 0.35,
      minY: baseTopY,
      maxY: baseTopY + 0.09,
      minZ: -0.10,
      maxZ: 0.10,
      baseColor: baseColor,
    );

    // 3c. Optical Tube Assembly (pivots on Altitude)
    // Rear mirror cell
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAltAz(local, altRad, azRad, pivotY),
      radiusFront: 0.22,
      radiusBack: 0.20,
      zStart: -0.44,
      zEnd: -0.26,
      segments: 18,
      baseColor: ringAccentColor,
      capBackColor: baseColor,
    );

    // Main optical tube barrel
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAltAz(local, altRad, azRad, pivotY),
      radiusFront: 0.21,
      radiusBack: 0.21,
      zStart: -0.26,
      zEnd: 0.56,
      segments: 18,
      baseColor: tubeColor,
    );

    // Structural rib ring (matches sketch)
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAltAz(local, altRad, azRad, pivotY),
      radiusFront: 0.222,
      radiusBack: 0.222,
      zStart: 0.18,
      zEnd: 0.24,
      segments: 18,
      baseColor: ringAccentColor,
    );

    // Front dew shield + objective lens
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAltAz(local, altRad, azRad, pivotY),
      radiusFront: 0.23,
      radiusBack: 0.22,
      zStart: 0.56,
      zEnd: 0.80,
      segments: 18,
      baseColor: ringAccentColor,
      capFrontColor: lensColor,
    );

    // Side Finderscope / AI Guide Camera (matches sketch)
    _addCylinder(
      polys: polys,
      size: size,
      transform: (local) => _rotAltAz(
        _V3(local.x + 0.20, local.y + 0.17, local.z),
        altRad,
        azRad,
        pivotY,
      ),
      radiusFront: 0.048,
      radiusBack: 0.048,
      zStart: -0.18,
      zEnd: 0.20,
      segments: 10,
      baseColor: colors.accent,
      capFrontColor: lensColor,
      capBackColor: baseColor,
    );

    polys.sort((a, b) => a.depth.compareTo(b.depth));

    for (final poly in polys) {
      final path = Path()..addPolygon(poly.points, true);
      canvas.drawPath(path, Paint()..color = poly.fill);
      if (poly.stroke != null) {
        canvas.drawPath(
          path,
          Paint()
            ..color = poly.stroke!
            ..style = PaintingStyle.stroke
            ..strokeWidth = poly.strokeWidth
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // 4. Azimuth Indicator Dot on the turntable rim
    final azDotWorld = _rotAz(const _V3(0, baseTopY + 0.01, 0.36), azRad);
    final azDotPt = _project(_toCamera(azDotWorld), size);
    canvas.drawCircle(
      azDotPt,
      6.0,
      Paint()..color = colors.accent.withValues(alpha: 0.32),
    );
    canvas.drawCircle(azDotPt, 3.4, Paint()..color = colors.accent);

    // 5. Sightline Beam when Slewing or Tracking
    if (mountState == MountState.slewing || mountState == MountState.tracking) {
      final start = _rotAltAz(const _V3(0, 0, 0.80), altRad, azRad, pivotY);
      final end = _rotAltAz(const _V3(0, 0, 1.95), altRad, azRad, pivotY);
      final pStart = _project(_toCamera(start), size);
      final pEnd = _project(_toCamera(end), size);

      final beamColor =
          mountState == MountState.tracking ? colors.success : colors.warning;
      canvas.drawLine(
        pStart,
        pEnd,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              beamColor.withValues(alpha: 0.90),
              beamColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromPoints(pStart, pEnd))
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6. 3D Celestial Target Object in the sky dome (clamped inside canvas so it is always clearly visible)
    if (targetAzDeg != null && targetAltDeg != null) {
      final tAz = targetAzDeg! * math.pi / 180.0;
      final tAlt = targetAltDeg! * math.pi / 180.0;
      final tPos = _rotAltAz(const _V3(0, 0, 1.48), tAlt, tAz, pivotY);
      final rawPt = _project(_toCamera(tPos), size);
      final tPt = Offset(
        rawPt.dx.clamp(48.0, size.width - 48.0),
        rawPt.dy.clamp(46.0, size.height - 46.0),
      );

      // Connect tube tip to celestial object with a subtle dashed/glowing sightline
      final tubeTip = _project(
        _toCamera(_rotAltAz(const _V3(0, 0, 0.80), altRad, azRad, pivotY)),
        size,
      );
      canvas.drawLine(
        tubeTip,
        tPt,
        Paint()
          ..color = (mountState == MountState.tracking
                  ? colors.success
                  : colors.warning)
              .withValues(alpha: 0.35)
          ..strokeWidth = 1.4,
      );

      _paint3DCelestialObject(canvas, tPt, targetId, targetCategory);
    }
  }

  void _paint3DCelestialObject(
    Canvas canvas,
    Offset center,
    String? id,
    TargetCategory? cat,
  ) {
    const r = 17.0;
    // Soft outer atmospheric glow
    canvas.drawCircle(
      center,
      r * 1.9,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors.accent.withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.9)),
    );

    if (colors.isNightMode) {
      canvas.drawCircle(center, r * 0.7, Paint()..color = colors.accent);
      return;
    }

    switch (id) {
      case 'saturn':
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(-0.38);
        final ringP = Paint()
          ..color = const Color(0xFFFDE68A).withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;
        canvas.drawArc(
          Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.9),
          math.pi,
          math.pi,
          false,
          ringP,
        );
        canvas.restore();

        canvas.drawCircle(
          center,
          r * 0.78,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.35),
              colors: [Color(0xFFFEF3C7), Color(0xFFD97706)],
            ).createShader(Rect.fromCircle(center: center, radius: r * 0.78)),
        );

        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(-0.38);
        canvas.drawArc(
          Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.9),
          0,
          math.pi,
          false,
          ringP,
        );
        canvas.restore();
      case 'jupiter':
        final rect = Rect.fromCircle(center: center, radius: r * 0.92);
        canvas.save();
        canvas.clipPath(Path()..addOval(rect));
        canvas.drawCircle(
          center,
          r * 0.92,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFDE68A),
                Color(0xFFD97706),
                Color(0xFFFEF3C7),
                Color(0xFFB45309),
              ],
            ).createShader(rect),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: center + const Offset(3, 2.5),
            width: 5.5,
            height: 3.2,
          ),
          Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.8),
        );
        canvas.restore();
      case 'mars':
        canvas.drawCircle(
          center,
          r * 0.85,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.35),
              colors: [Color(0xFFFCA5A5), Color(0xFFDC2626), Color(0xFF7F1D1D)],
            ).createShader(Rect.fromCircle(center: center, radius: r * 0.85)),
        );
      case 'venus':
        canvas.drawCircle(
          center,
          r * 0.85,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.35),
              colors: [Color(0xFFFEF9C3), Color(0xFFF59E0B)],
            ).createShader(Rect.fromCircle(center: center, radius: r * 0.85)),
        );
      case 'moon':
        canvas.drawCircle(
          center,
          r * 0.92,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.35),
              colors: [Color(0xFFF8FAFC), Color(0xFF94A3B8)],
            ).createShader(Rect.fromCircle(center: center, radius: r * 0.92)),
        );
        canvas.drawCircle(
          center + const Offset(-3, -2),
          2.2,
          Paint()..color = const Color(0xFF64748B).withValues(alpha: 0.45),
        );
        canvas.drawCircle(
          center + const Offset(3.5, 3),
          1.7,
          Paint()..color = const Color(0xFF64748B).withValues(alpha: 0.4),
        );
      case 'm31':
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(-0.45);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: r * 2.4, height: r * 0.85),
          Paint()..color = const Color(0xFFA5B4FC).withValues(alpha: 0.45),
        );
        canvas.drawCircle(Offset.zero, 3.2, Paint()..color = Colors.white);
        canvas.restore();
      case 'm42':
      case 'm57':
        canvas.drawCircle(
          center - const Offset(2.5, 0),
          r * 0.8,
          Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.42),
        );
        canvas.drawCircle(
          center + const Offset(2.5, 1),
          r * 0.75,
          Paint()..color = const Color(0xFF60A5FA).withValues(alpha: 0.48),
        );
        canvas.drawCircle(center, 2.5, Paint()..color = Colors.white);
      default:
        final starColor = id == 'betelgeuse'
            ? const Color(0xFFFB923C)
            : id == 'polaris'
                ? const Color(0xFFFDE047)
                : const Color(0xFF93C5FD);
        const inner = 3.0;
        final p = Path()
          ..moveTo(center.dx, center.dy - r)
          ..lineTo(center.dx + inner, center.dy - inner)
          ..lineTo(center.dx + r, center.dy)
          ..lineTo(center.dx + inner, center.dy + inner)
          ..lineTo(center.dx, center.dy + r)
          ..lineTo(center.dx - inner, center.dy + inner)
          ..lineTo(center.dx - r, center.dy)
          ..lineTo(center.dx - inner, center.dy - inner)
          ..close();
        canvas.drawPath(p, Paint()..color = starColor);
        canvas.drawCircle(center, 2.6, Paint()..color = Colors.white);
    }

    if (targetName != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: targetName!.toUpperCase(),
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: colors.textPrimary.withValues(alpha: 0.9),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center + Offset(-tp.width / 2, r + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _Skykid3DPainter oldDelegate) {
    return oldDelegate.azimuthDeg != azimuthDeg ||
        oldDelegate.altitudeDeg != altitudeDeg ||
        oldDelegate.targetId != targetId ||
        oldDelegate.targetName != targetName ||
        oldDelegate.targetAzDeg != targetAzDeg ||
        oldDelegate.targetAltDeg != targetAltDeg ||
        oldDelegate.mountState != mountState ||
        oldDelegate.cameraYaw != cameraYaw ||
        oldDelegate.cameraPitch != cameraPitch ||
        oldDelegate.colors != colors;
  }
}
