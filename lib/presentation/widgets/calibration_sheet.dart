import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/glass_widgets.dart';
import '../state/location_controller.dart';
import '../state/mount_controller.dart';

Future<void> showCalibrationSheet(BuildContext context) {
  final c = context.skykid;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Theme(
      data: Theme.of(context),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.84,
          ),
          decoration: BoxDecoration(
            color: c.glassFillStrong,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: c.glassBorder),
          ),
          child: const _CalibrationSheetBody(),
        ),
      ),
    ),
  );
}

class _CalibrationSheetBody extends StatelessWidget {
  const _CalibrationSheetBody();

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final mount = context.watch<MountController>();
    final loc = context.watch<LocationController>();
    final cal = mount.calibration;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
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
                child: Text(
                  'Mount Calibration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${cal.completedCount}/5 Ready',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CalTile(
            step: '1',
            title: 'Set Home Position (0° / 0°)',
            subtitle: 'Align Azimuth North & Tube level (Hall sensors)',
            done: cal.homeCalibrated,
            action: 'Set Home',
            onTap: mount.calibrateHome,
          ),
          const SizedBox(height: 8),
          _CalTile(
            step: '2',
            title: 'Calibrate Compass (QMC5883L)',
            subtitle: 'Magnetic North offset verification',
            done: cal.compassCalibrated,
            action: 'Calibrate',
            onTap: mount.calibrateCompass,
          ),
          const SizedBox(height: 8),
          _CalTile(
            step: '3',
            title: 'Level IMU (MPU6050)',
            subtitle: 'Tripod & fork pitch/roll within ±0.2°',
            done: cal.imuLeveled,
            action: 'Verify',
            onTap: mount.levelImu,
          ),
          const SizedBox(height: 8),
          _CalTile(
            step: '4',
            title: 'Sync UTC Time',
            subtitle:
                'UTC ${mount.simUtcTime.toIso8601String().substring(11, 19)}',
            done: cal.timeSynced,
            action: 'Sync',
            onTap: mount.syncTimeNtp,
          ),
          const SizedBox(height: 8),
          _CalTile(
            step: '5',
            title: 'GPS Location (NEO-6M / Phone)',
            subtitle:
                '${loc.latitudeDeg.toStringAsFixed(3)}°, ${loc.longitudeDeg.toStringAsFixed(3)}°',
            done: true,
            action: loc.isFetchingGps ? 'Locating…' : 'Refresh',
            onTap: loc.isFetchingGps ? null : loc.detectGpsLocation,
          ),
        ],
      ),
    );
  }
}

class _CalTile extends StatelessWidget {
  const _CalTile({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.action,
    required this.onTap,
  });

  final String step;
  final String title;
  final String subtitle;
  final bool done;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      borderColor: done ? c.success.withValues(alpha: 0.45) : c.glassBorder,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: (done ? c.success : c.accent).withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: done
                  ? Icon(Icons.check, size: 16, color: c.success)
                  : Text(
                      step,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.accent,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTheme.tabular.copyWith(
                    fontSize: 11.5,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              side: BorderSide(color: c.glassBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              action,
              style: TextStyle(fontSize: 11.5, color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
