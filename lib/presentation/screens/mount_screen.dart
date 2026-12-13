import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/glass_widgets.dart';
import '../../domain/entities/mount_telemetry.dart';
import '../../domain/services/astronomy_engine.dart';
import '../../domain/services/celestial_catalog.dart';
import '../state/location_controller.dart';
import '../state/mount_controller.dart';
import '../widgets/celestial_icons.dart';
import '../widgets/skykid_app_bar.dart';
import '../widgets/telescope_3d_viewer.dart';

class MountScreen extends StatefulWidget {
  const MountScreen({super.key});

  @override
  State<MountScreen> createState() => _MountScreenState();
}

class _MountScreenState extends State<MountScreen> {
  double _stepDeg = 2.0;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final mount = context.watch<MountController>();
    final loc = context.watch<LocationController>();

    final statusColor = !mount.isConnected
        ? c.muted
        : mount.mountState == MountState.slewing
            ? c.warning
            : mount.mountState == MountState.tracking
                ? c.success
                : c.accent;

    final isTargetOrSlewing = mount.activeTarget != null ||
        mount.mountState == MountState.slewing;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: const SkykidAppBar(subtitle: '3D Mount'),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
          children: [
            // Interactive 3D Telescope + 3D Target Visualizer
            Telescope3DViewer(
              azimuthDeg: mount.currentAzDeg,
              altitudeDeg: mount.currentAltDeg,
              mountState: mount.mountState,
              targetName: mount.activeTarget?.name,
              targetId: mount.activeTarget?.id,
              targetCategory: mount.activeTarget?.category,
              targetAzDeg: mount.targetAzDeg,
              targetAltDeg: mount.targetAltDeg,
              height: 335,
            ),

            const SizedBox(height: 10),

            // Quick Target Strip (matching Skykid web simulator)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: CelestialCatalog.targets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final t = CelestialCatalog.targets[index];
                  final hz = AstronomyEngine.getHorizontal(
                    target: t,
                    latitudeDeg: loc.latitudeDeg,
                    longitudeDeg: loc.longitudeDeg,
                    utcTime: mount.simUtcTime,
                  );
                  final isUp = hz.isAboveHorizon;
                  final isSel = mount.activeTarget?.id == t.id;

                  return Opacity(
                    opacity: isUp ? 1.0 : 0.42,
                    child: InkWell(
                      onTap: (isUp && mount.isConnected)
                          ? () => mount.goToTarget(t)
                          : null,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSel ? c.accentSoft : c.glassFillStrong,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSel ? c.accent : c.glassBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              t.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isSel ? c.accent : c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isUp ? '${hz.altitudeDeg.round()}°' : 'down',
                              style: AppTheme.tabular.copyWith(
                                fontSize: 11,
                                color: isUp ? c.textSecondary : c.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            if (mount.noticeBanner != null) ...[
              const SizedBox(height: 10),
              GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                borderRadius: 16,
                borderColor: c.warning.withValues(alpha: 0.6),
                child: Row(
                  children: [
                    Icon(CupertinoIcons.exclamationmark_circle,
                        size: 18, color: c.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        mount.noticeBanner!,
                        style: TextStyle(fontSize: 12, color: c.textPrimary),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: mount.clearNotice,
                      icon: Icon(CupertinoIcons.xmark,
                          size: 15, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Status & Tracking Card
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 18,
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withValues(alpha: 0.55),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mount.statusLabel,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mount.keepTracking
                              ? 'Sidereal tracking enabled'
                              : 'Tracking paused (fixed Alt/Az)',
                          style:
                              TextStyle(fontSize: 11.5, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: mount.keepTracking,
                    onChanged: mount.setKeepTracking,
                    activeThumbColor: c.accent,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Clock Speed Card
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              borderRadius: 18,
              child: Row(
                children: [
                  Icon(CupertinoIcons.clock, size: 17, color: c.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Time Warp',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  _GlassPill(
                    label: '1x',
                    selected: mount.timeSpeed == 1.0,
                    onTap: mount.resetClockToNow,
                  ),
                  const SizedBox(width: 6),
                  _GlassPill(
                    label: '60x',
                    selected: mount.timeSpeed == 60.0,
                    onTap: () => mount.setTimeSpeed(60.0),
                  ),
                  const SizedBox(width: 6),
                  _GlassPill(
                    label: '600x',
                    selected: mount.timeSpeed == 600.0,
                    onTap: () => mount.setTimeSpeed(600.0),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Manual Fine Control Card + Contextual STOP (X) vs Choose Target
            GlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(CupertinoIcons.move, size: 17, color: c.accent),
                      const SizedBox(width: 8),
                      Text(
                        'Manual Slew',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      for (final s in [0.5, 2.0, 10.0]) ...[
                        _GlassPill(
                          label: '${s == 0.5 ? '0.5' : s.toInt()}°',
                          selected: _stepDeg == s,
                          onTap: () => setState(() => _stepDeg = s),
                        ),
                        if (s != 10.0) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Column(
                    children: [
                      _JogButton(
                        icon: CupertinoIcons.chevron_up,
                        label: 'ALT +',
                        enabled: mount.isConnected,
                        onTap: () => mount.nudge(0, _stepDeg),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _JogButton(
                            icon: CupertinoIcons.chevron_left,
                            label: 'AZ -',
                            enabled: mount.isConnected,
                            onTap: () => mount.nudge(-_stepDeg, 0),
                          ),
                          const SizedBox(width: 12),
                          _JogButton(
                            icon: CupertinoIcons.house,
                            label: 'PARK',
                            enabled: mount.isConnected,
                            onTap: mount.parkHome,
                          ),
                          const SizedBox(width: 12),
                          _JogButton(
                            icon: CupertinoIcons.chevron_right,
                            label: 'AZ +',
                            enabled: mount.isConnected,
                            onTap: () => mount.nudge(_stepDeg, 0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _JogButton(
                        icon: CupertinoIcons.chevron_down,
                        label: 'ALT -',
                        enabled: mount.isConnected,
                        onTap: () => mount.nudge(0, -_stepDeg),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Contextual Primary Action:
                  // - Slewing / Tracking -> STOP (X)
                  // - Idle / Parked      -> Choose Target
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: isTargetOrSlewing
                        ? OutlinedButton.icon(
                            onPressed: mount.isConnected
                                ? mount.stopAndUnlock
                                : null,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: c.danger,
                              side: BorderSide(
                                  color: c.danger.withValues(alpha: 0.6)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(CupertinoIcons.stop_circle,
                                size: 19),
                            label: const Text(
                              'STOP (X)',
                              style: TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w700),
                            ),
                          )
                        : FilledButton.tonalIcon(
                            onPressed: () => context.go('/targets'),
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: TargetsTabIcon(color: c.accent, size: 18),
                            label: const Text(
                              'Choose Target',
                              style: TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : c.background.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? c.accent : c.glassBorder),
        ),
        child: Text(
          label,
          style: AppTheme.tabular.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? c.accent : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _JogButton extends StatelessWidget {
  const _JogButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Material(
      color: c.glassFillStrong,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 74,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.glassBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: enabled ? c.textPrimary : c.muted),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: enabled ? c.textSecondary : c.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
