import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/glass_widgets.dart';
import '../../domain/entities/celestial_target.dart';
import '../../domain/entities/coordinates.dart';
import '../../domain/services/astronomy_engine.dart';
import '../../domain/services/celestial_catalog.dart';
import '../state/location_controller.dart';
import '../state/mount_controller.dart';
import '../widgets/celestial_icons.dart';
import '../widgets/location_map_picker_sheet.dart';
import '../widgets/skykid_app_bar.dart';

class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key});

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen> {
  TargetCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final loc = context.watch<LocationController>();
    final mount = context.watch<MountController>();

    final filtered = _selectedCategory == null
        ? CelestialCatalog.targets
        : CelestialCatalog.targets
            .where((t) => t.category == _selectedCategory)
            .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: const SkykidAppBar(subtitle: 'Sky Targets'),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 6),
            // Observer Location + Interactive Map Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                borderRadius: 18,
                onTap: () => showLocationMapPickerSheet(context),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(Icons.map_outlined, size: 19, color: c.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.locationLabel,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            'Lat ${loc.latitudeDeg.toStringAsFixed(2)}° · Lon ${loc.longitudeDeg.toStringAsFixed(2)}° · UTC ${mount.simUtcTime.hour.toString().padLeft(2, '0')}:${mount.simUtcTime.minute.toString().padLeft(2, '0')}',
                            style: AppTheme.tabular.copyWith(
                              fontSize: 11.5,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Map',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Category Filter Chips
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _GlassFilterChip(
                    label: 'All',
                    selected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  for (final cat in TargetCategory.values) ...[
                    _GlassFilterChip(
                      label: cat.label,
                      selected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Target List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                itemCount: filtered.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == filtered.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'The Sun is excluded for optical safety. Planetary positions use ~1° Keplerian elements.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                      ),
                    );
                  }

                  final target = filtered[index];
                  final hz = AstronomyEngine.getHorizontal(
                    target: target,
                    latitudeDeg: loc.latitudeDeg,
                    longitudeDeg: loc.longitudeDeg,
                    utcTime: mount.simUtcTime,
                  );
                  final isVisible = hz.isAboveHorizon;
                  final isActive = mount.activeTarget?.id == target.id;

                  return Opacity(
                    opacity: isVisible ? 1.0 : 0.45,
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 18,
                      strong: isActive,
                      borderColor: isActive ? c.accent : c.glassBorder,
                      onTap: () => _showTargetSheet(context, target, hz),
                      child: Row(
                        children: [
                          CelestialTargetIcon(
                            target: target,
                            size: 44,
                            dimmed: !isVisible,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      target.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    if (isActive) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: c.accentSoft,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          mount.mountState.name == 'slewing'
                                              ? 'SLEWING'
                                              : 'LOCKED',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: c.accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  target.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                isVisible
                                    ? 'Alt ${hz.altitudeDeg.toStringAsFixed(0)}°'
                                    : 'Below Horizon',
                                style: AppTheme.tabular.copyWith(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isVisible ? c.success : c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Az ${hz.azimuthDeg.toStringAsFixed(0)}° ${AstronomyEngine.cardinalDirection(hz.azimuthDeg)}',
                                style: AppTheme.tabular.copyWith(
                                  fontSize: 11.5,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTargetSheet(
    BuildContext context,
    CelestialTarget target,
    HorizontalCoords hz,
  ) {
    final c = context.skykid;
    final mount = context.read<MountController>();
    final eq = AstronomyEngine.getEquatorial(target, mount.simUtcTime);
    final canGo = mount.isConnected && hz.isAboveHorizon;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Theme(
          data: Theme.of(context),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              decoration: BoxDecoration(
                color: c.glassFillStrong,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: c.glassBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.glassBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              target.name,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              '${target.subtitle} · Mag ${target.magnitude.toStringAsFixed(1)}',
                              style: TextStyle(
                                  fontSize: 13, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: (hz.isAboveHorizon ? c.success : c.muted)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          hz.isAboveHorizon ? 'Visible' : 'Below Horizon',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                hz.isAboveHorizon ? c.success : c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CoordStat(
                          label: 'Azimuth',
                          value:
                              '${hz.azimuthDeg.toStringAsFixed(1)}° ${AstronomyEngine.cardinalDirection(hz.azimuthDeg)}',
                        ),
                        _CoordStat(
                          label: 'Altitude',
                          value: '${hz.altitudeDeg.toStringAsFixed(1)}°',
                        ),
                        _CoordStat(
                          label: 'RA / Dec',
                          value:
                              '${AstronomyEngine.formatRaHms(eq.raDeg)}\n${AstronomyEngine.formatDecDms(eq.decDeg)}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: canGo
                          ? () async {
                              await mount.goToTarget(target);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) context.go('/mount');
                            }
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor:
                            c.isDark ? const Color(0xFF070B14) : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.track_changes),
                      label: Text(
                        !mount.isConnected
                            ? 'Connect Telescope First'
                            : !hz.isAboveHorizon
                                ? 'Target Below Horizon'
                                : 'Slew & View in 3D Mount',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlassFilterChip extends StatelessWidget {
  const _GlassFilterChip({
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
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : c.glassFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.accent : c.glassBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.accent : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _CoordStat extends StatelessWidget {
  const _CoordStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTheme.tabular.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
      ],
    );
  }
}
