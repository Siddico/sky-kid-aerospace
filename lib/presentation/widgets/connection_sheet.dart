import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/glass_widgets.dart';
import '../state/mount_controller.dart';
import '../state/theme_controller.dart';

Future<void> showConnectionSheet(BuildContext context) {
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
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          decoration: BoxDecoration(
            color: c.glassFillStrong,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: c.glassBorder),
          ),
          child: const _ConnectionSheetBody(),
        ),
      ),
    ),
  );
}

class _ConnectionSheetBody extends StatelessWidget {
  const _ConnectionSheetBody();

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final mount = context.watch<MountController>();
    final theme = context.watch<ThemeController>();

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
          Text(
            'Mount Connection & Theme',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Simulator Mode Card
          GlassCard(
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(CupertinoIcons.sparkles, size: 18, color: c.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SIM (Simulator Mode)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        'Simulate telescope motion & sky tracking without hardware.',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: mount.simulatorMode,
                  onChanged: mount.setSimulatorMode,
                  activeThumbColor: c.accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // BLE Hardware Scanner Card with animated search state
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(CupertinoIcons.bluetooth,
                          size: 18, color: c.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Telescope Mount (BLE)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            mount.connectedDevice != null
                                ? 'Connected to hardware'
                                : 'Pair via Bluetooth Low Energy',
                            style: TextStyle(
                                fontSize: 11.5, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: mount.isScanning ? null : mount.startBleScan,
                      icon: Icon(
                        mount.isScanning
                            ? CupertinoIcons.antenna_radiowaves_left_right
                            : CupertinoIcons.search,
                        size: 15,
                      ),
                      label: Text(mount.isScanning ? 'Scanning…' : 'Scan'),
                    ),
                  ],
                ),

                if (mount.isScanning) ...[
                  const SizedBox(height: 12),
                  const _BleScanningBanner(),
                ],

                if (mount.bleError != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: c.warning.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        Icon(CupertinoIcons.info_circle,
                            size: 15, color: c.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            mount.bleError!,
                            style:
                                TextStyle(fontSize: 11.5, color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (mount.connectedDevice != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: c.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: c.success.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(CupertinoIcons.checkmark_seal_fill,
                            size: 18, color: c.success),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            mount.connectedDevice!.platformName.isEmpty
                                ? 'Skykid Mount'
                                : mount.connectedDevice!.platformName,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: mount.disconnectBle,
                          child: const Text('Disconnect'),
                        ),
                      ],
                    ),
                  ),
                ] else if (mount.scanResults.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (final r in mount.scanResults.take(5))
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: c.background.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(CupertinoIcons.radiowaves_right,
                              size: 16, color: c.accent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.device.platformName.isEmpty
                                      ? 'BLE Device'
                                      : r.device.platformName,
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Signal: ${r.rssi} dBm',
                                  style: TextStyle(
                                      fontSize: 11, color: c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => mount.connectBleDevice(r.device),
                            child: const Text('Connect'),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Theme Mode Selector
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final m in SkykidThemeMode.values) ...[
                      Expanded(
                        child: InkWell(
                          onTap: () => theme.setMode(m),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: theme.mode == m
                                  ? c.accentSoft
                                  : c.background.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    theme.mode == m ? c.accent : c.glassBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  m.icon,
                                  size: 19,
                                  color: theme.mode == m
                                      ? c.accent
                                      : c.textSecondary,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  m.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: theme.mode == m
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: theme.mode == m
                                        ? c.textPrimary
                                        : c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (m != SkykidThemeMode.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BleScanningBanner extends StatefulWidget {
  const _BleScanningBanner();

  @override
  State<_BleScanningBanner> createState() => _BleScanningBannerState();
}

class _BleScanningBannerState extends State<_BleScanningBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final scale = 0.85 + 0.3 * _ctrl.value;
              final alpha = (1.0 - _ctrl.value).clamp(0.15, 0.9);
              return Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.accent.withValues(alpha: alpha),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Searching nearby Bluetooth devices…',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
