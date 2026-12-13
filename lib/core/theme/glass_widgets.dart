import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Atmospheric cosmic gradient backdrop that gives frosted glass surfaces depth.
class CosmicBackdrop extends StatelessWidget {
  const CosmicBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top-left atmospheric orb
          Positioned(
            top: -110,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      c.backgroundOrbA.withValues(alpha: c.isDark ? 0.36 : 0.45),
                      c.backgroundOrbA.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Bottom-right atmospheric orb
          Positioned(
            bottom: -120,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      c.backgroundOrbB.withValues(alpha: c.isDark ? 0.26 : 0.38),
                      c.backgroundOrbB.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Frosted glass container with blur, specular border, and subtle gradient sheen.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 20,
    this.borderColor,
    this.blurSigma = 18,
    this.strong = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final double blurSigma;
  final bool strong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final radius = BorderRadius.circular(borderRadius);
    final fill = strong ? c.glassFillStrong : c.glassFill;

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                fill,
                fill.withValues(alpha: (fill.a * 0.82).clamp(0.0, 1.0)),
              ],
            ),
            border: Border.all(
              color: borderColor ?? c.glassBorder,
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: c.isDark ? 0.28 : 0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: content,
        ),
      );
    }
    return content;
  }
}
