import 'celestial_target.dart';

enum MountState {
  disconnected,
  idle,
  slewing,
  tracking,
  parked,
}

class CalibrationStatus {
  const CalibrationStatus({
    this.homeCalibrated = false,
    this.compassCalibrated = false,
    this.imuLeveled = true,
    this.timeSynced = true,
  });

  final bool homeCalibrated;
  final bool compassCalibrated;
  final bool imuLeveled;
  final bool timeSynced;

  CalibrationStatus copyWith({
    bool? homeCalibrated,
    bool? compassCalibrated,
    bool? imuLeveled,
    bool? timeSynced,
  }) {
    return CalibrationStatus(
      homeCalibrated: homeCalibrated ?? this.homeCalibrated,
      compassCalibrated: compassCalibrated ?? this.compassCalibrated,
      imuLeveled: imuLeveled ?? this.imuLeveled,
      timeSynced: timeSynced ?? this.timeSynced,
    );
  }

  int get completedCount =>
      (homeCalibrated ? 1 : 0) +
      (compassCalibrated ? 1 : 0) +
      (imuLeveled ? 1 : 0) +
      (timeSynced ? 1 : 0) +
      1; // GPS always has valid coordinates
}

class MountTelemetry {
  const MountTelemetry({
    required this.currentAzDeg,
    required this.currentAltDeg,
    required this.mountState,
    required this.isConnected,
    required this.simulatorMode,
    this.targetAzDeg,
    this.targetAltDeg,
    this.activeTarget,
    this.lastCommand = '—',
  });

  final double currentAzDeg;
  final double currentAltDeg;
  final double? targetAzDeg;
  final double? targetAltDeg;
  final CelestialTarget? activeTarget;
  final MountState mountState;
  final bool isConnected;
  final bool simulatorMode;
  final String lastCommand;

  /// Manual controls are locked whenever a target is actively selected/tracking.
  bool get isManualLocked => activeTarget != null;
}
