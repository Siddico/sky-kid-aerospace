import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../state/mount_controller.dart';
import '../state/theme_controller.dart';
import 'calibration_sheet.dart';
import 'connection_sheet.dart';
import 'skykid_logo.dart';

class SkykidAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SkykidAppBar({super.key, required this.subtitle});

  final String subtitle;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final mount = context.watch<MountController>();
    final theme = context.watch<ThemeController>();

    final dotColor = !mount.isConnected
        ? c.muted
        : mount.mountState.name == 'slewing'
            ? c.warning
            : mount.mountState.name == 'tracking'
                ? c.success
                : c.accent;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                c.glassFillStrong.withValues(alpha: 0.90),
                c.glassFill.withValues(alpha: 0.72),
              ],
            ),
            border: Border(
              bottom: BorderSide(color: c.glassBorder, width: 1),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const SkykidLogoMark(size: 38),
                  const SizedBox(width: 11),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'SKYKID',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: c.starGold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'SMART SCOPE',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                color: c.starGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Calibration Sheet Button
                  _GlassIconButton(
                    tooltip:
                        'Calibration (${mount.calibration.completedCount}/5)',
                    icon: CupertinoIcons.compass,
                    onTap: () => showCalibrationSheet(context),
                  ),
                  const SizedBox(width: 7),

                  // Theme Cycle Button (Dark Glass -> Light Glass -> Red Night)
                  _GlassIconButton(
                    tooltip: 'Theme: ${theme.mode.label}',
                    icon: theme.mode.icon,
                    isActive: theme.mode == SkykidThemeMode.night,
                    onTap: theme.cycleMode,
                  ),
                  const SizedBox(width: 7),

                  // Connection Pill (opens Connection & BLE Sheet)
                  InkWell(
                    onTap: () => showConnectionSheet(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      decoration: BoxDecoration(
                        color: c.glassFillStrong,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: mount.isConnected
                              ? dotColor.withValues(alpha: 0.55)
                              : c.glassBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: dotColor.withValues(alpha: 0.6),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            mount.isConnected
                                ? (mount.simulatorMode ? 'SIM' : 'BLE')
                                : 'OFF',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isActive ? c.accentSoft : c.glassFillStrong,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? c.accent : c.glassBorder,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isActive ? c.accent : c.textSecondary,
          ),
        ),
      ),
    );
  }
}
