import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../core/constants/ble_protocol.dart';
import '../../data/repositories/ble_mount_repository.dart';
import '../../domain/entities/celestial_target.dart';
import '../../domain/entities/mount_telemetry.dart';
import '../../domain/services/astronomy_engine.dart';

class MountController extends ChangeNotifier {
  MountController({BleMountRepository? bleRepository})
      : _bleRepo = bleRepository ?? BleMountRepository() {
    _startLoop();
  }

  final BleMountRepository _bleRepo;

  // Connection & mode
  bool _simulatorMode = true;
  bool _isConnected = true;
  bool _isScanning = false;
  List<ScanResult> _scanResults = [];
  String? _bleError;

  // Mount kinematics
  double _currentAzDeg = 0.0;
  double _currentAltDeg = 20.0;
  double? _targetAzDeg;
  double? _targetAltDeg;

  CelestialTarget? _activeTarget;
  MountState _mountState = MountState.idle;
  bool _keepTracking = true;
  double _timeSpeed = 1.0;
  DateTime _simUtcTime = DateTime.now().toUtc();
  String _lastCommand = '—';
  String? _noticeBanner;

  // Observer coordinates synced from LocationController
  double _latDeg = 30.0444;
  double _lonDeg = 31.2357;

  CalibrationStatus _calibration = const CalibrationStatus();

  Timer? _loopTimer;
  DateTime _lastTick = DateTime.now();

  // Getters
  bool get simulatorMode => _simulatorMode;
  bool get isConnected => _isConnected;
  bool get isScanning => _isScanning;
  List<ScanResult> get scanResults => _scanResults;
  BluetoothDevice? get connectedDevice => _bleRepo.connectedDevice;
  String? get bleError => _bleError;
  String? get noticeBanner => _noticeBanner;

  double get currentAzDeg => _currentAzDeg;
  double get currentAltDeg => _currentAltDeg;
  double? get targetAzDeg => _targetAzDeg;
  double? get targetAltDeg => _targetAltDeg;

  CelestialTarget? get activeTarget => _activeTarget;
  MountState get mountState => _mountState;
  bool get keepTracking => _keepTracking;
  double get timeSpeed => _timeSpeed;
  DateTime get simUtcTime => _simUtcTime;
  String get lastCommand => _lastCommand;
  CalibrationStatus get calibration => _calibration;

  /// Manual slewing is always available when connected; nudging releases auto-tracking.
  bool get isManualLocked => false;

  String get statusLabel {
    if (!_isConnected) return 'Disconnected';
    switch (_mountState) {
      case MountState.disconnected:
        return 'Disconnected';
      case MountState.idle:
        return _activeTarget == null
            ? 'Ready · Manual or Pick Target'
            : 'Pointed at ${_activeTarget!.name}';
      case MountState.slewing:
        return _activeTarget == null
            ? 'Slewing to Home (0°, 0°)…'
            : 'Slewing to ${_activeTarget!.name}…';
      case MountState.tracking:
        return 'Tracking ${_activeTarget?.name ?? 'target'}';
      case MountState.parked:
        return 'Parked at Home (0°, 0°)';
    }
  }

  void syncObserverLocation(double latDeg, double lonDeg) {
    if ((_latDeg - latDeg).abs() < 1e-6 && (_lonDeg - lonDeg).abs() < 1e-6) {
      return;
    }
    _latDeg = latDeg;
    _lonDeg = lonDeg;
    // Immediately re-evaluate active target if one is locked
    if (_isConnected && _activeTarget != null) {
      final hz = AstronomyEngine.getHorizontal(
        target: _activeTarget!,
        latitudeDeg: _latDeg,
        longitudeDeg: _lonDeg,
        utcTime: _simUtcTime,
      );
      if (!hz.isAboveHorizon) {
        _noticeBanner =
            '${_activeTarget!.name} is below the horizon at this location. Tracking unlocked.';
        _activeTarget = null;
        _targetAzDeg = null;
        _targetAltDeg = null;
        _mountState = MountState.idle;
      } else {
        _targetAzDeg = hz.azimuthDeg;
        _targetAltDeg = hz.altitudeDeg;
        _mountState = MountState.slewing;
      }
    }
    notifyListeners();
  }

  void clearNotice() {
    _noticeBanner = null;
    notifyListeners();
  }

  void setTimeSpeed(double speed) {
    _timeSpeed = speed;
    notifyListeners();
  }

  void resetClockToNow() {
    _simUtcTime = DateTime.now().toUtc();
    _timeSpeed = 1.0;
    notifyListeners();
  }

  void setKeepTracking(bool value) {
    _keepTracking = value;
    if (!value && _mountState == MountState.tracking) {
      _mountState = MountState.idle;
    }
    notifyListeners();
  }

  void setSimulatorMode(bool enabled) {
    if (_simulatorMode == enabled) return;
    _simulatorMode = enabled;
    _bleError = null;
    if (enabled) {
      _bleRepo.disconnect();
      _isConnected = true;
      _mountState = MountState.idle;
    } else {
      _isConnected = _bleRepo.connectedDevice != null;
      _mountState = _isConnected ? MountState.idle : MountState.disconnected;
      if (!_isConnected) {
        _activeTarget = null;
        _targetAzDeg = null;
        _targetAltDeg = null;
      }
    }
    notifyListeners();
  }

  void toggleSimulatorConnection() {
    if (!_simulatorMode) return;
    _isConnected = !_isConnected;
    if (!_isConnected) {
      _activeTarget = null;
      _targetAzDeg = null;
      _targetAltDeg = null;
      _mountState = MountState.disconnected;
    } else {
      _mountState = MountState.idle;
    }
    notifyListeners();
  }

  Future<void> goToTarget(CelestialTarget target) async {
    if (!_isConnected) return;
    final hz = AstronomyEngine.getHorizontal(
      target: target,
      latitudeDeg: _latDeg,
      longitudeDeg: _lonDeg,
      utcTime: _simUtcTime,
    );
    if (!hz.isAboveHorizon) {
      _noticeBanner = '${target.name} is currently below the horizon.';
      notifyListeners();
      return;
    }

    _noticeBanner = null;
    _activeTarget = target;
    _targetAzDeg = hz.azimuthDeg;
    _targetAltDeg = hz.altitudeDeg;
    _mountState = MountState.slewing;

    final eq = AstronomyEngine.getEquatorial(target, _simUtcTime);
    final cmd = BleProtocol.buildTrackCommand(
      raDeg: eq.raDeg,
      decDeg: eq.decDeg,
      latDeg: _latDeg,
      lonDeg: _lonDeg,
      utcTime: _simUtcTime,
    );
    await _sendCommand(cmd);
    notifyListeners();
  }

  /// Stops slewing/tracking and unlocks manual control.
  Future<void> stopAndUnlock() async {
    _activeTarget = null;
    _targetAzDeg = null;
    _targetAltDeg = null;
    _noticeBanner = null;
    if (_isConnected) {
      _mountState = MountState.idle;
    }
    await _sendCommand(BleProtocol.stopCommand);
    notifyListeners();
  }

  Future<void> parkHome() async {
    if (!_isConnected) return;
    _activeTarget = null;
    _targetAzDeg = 0.0;
    _targetAltDeg = 0.0;
    _mountState = MountState.slewing;
    await _sendCommand(BleProtocol.stopCommand);
    notifyListeners();
  }

  /// Manual jog works anytime when connected (switches from auto-tracking to manual).
  void nudge(double dAz, double dAlt) {
    if (!_isConnected) return;
    _activeTarget = null;
    _targetAzDeg = null;
    _targetAltDeg = null;
    _mountState = MountState.idle;
    _currentAzDeg = AstronomyEngine.normalizeDeg(_currentAzDeg + dAz);
    _currentAltDeg = (_currentAltDeg + dAlt).clamp(0.0, 90.0);
    notifyListeners();
  }

  void calibrateHome() {
    _calibration = _calibration.copyWith(homeCalibrated: true);
    _currentAzDeg = 0.0;
    _currentAltDeg = 0.0;
    _activeTarget = null;
    _targetAzDeg = null;
    _targetAltDeg = null;
    if (_isConnected) _mountState = MountState.parked;
    notifyListeners();
  }

  void calibrateCompass() {
    _calibration = _calibration.copyWith(compassCalibrated: true);
    notifyListeners();
  }

  void levelImu() {
    _calibration = _calibration.copyWith(imuLeveled: true);
    notifyListeners();
  }

  void syncTimeNtp() {
    _calibration = _calibration.copyWith(timeSynced: true);
    _simUtcTime = DateTime.now().toUtc();
    notifyListeners();
  }

  Future<void> startBleScan() async {
    _bleError = null;
    _scanResults = [];
    _isScanning = true;
    notifyListeners();

    StreamSubscription<List<ScanResult>>? sub;
    try {
      final supported = await _bleRepo.isSupported();
      if (!supported) {
        _bleError = 'Bluetooth LE is not supported on this device.';
        _isScanning = false;
        notifyListeners();
        return;
      }
      sub = _bleRepo.scan().listen((results) {
        _scanResults = results;
        notifyListeners();
      });
      await Future<void>.delayed(const Duration(seconds: 6));
    } catch (e) {
      _bleError =
          'BLE scan unavailable (${e.toString().split('\n').first}). Simulator Mode is active.';
    } finally {
      await sub?.cancel();
      await _bleRepo.stopScan();
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> connectBleDevice(BluetoothDevice device) async {
    _bleError = null;
    try {
      await _bleRepo.connect(device);
      _simulatorMode = false;
      _isConnected = true;
      _mountState = MountState.idle;
    } catch (e) {
      _bleError = 'Failed to connect: ${e.toString().split('\n').first}';
    }
    notifyListeners();
  }

  Future<void> disconnectBle() async {
    await _bleRepo.disconnect();
    if (!_simulatorMode) {
      _isConnected = false;
      _mountState = MountState.disconnected;
      _activeTarget = null;
      _targetAzDeg = null;
      _targetAltDeg = null;
    }
    notifyListeners();
  }

  Future<void> _sendCommand(String cmd) async {
    _lastCommand = cmd;
    if (_simulatorMode) return;
    try {
      await _bleRepo.sendCommand(cmd);
    } catch (e) {
      _bleError = 'BLE write error: $e';
    }
  }

  void _startLoop() {
    _lastTick = DateTime.now();
    _loopTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      final now = DateTime.now();
      final dt = (now.difference(_lastTick).inMicroseconds / 1e6).clamp(0.0, 0.1);
      _lastTick = now;

      _simUtcTime = _simUtcTime.add(
        Duration(microseconds: (dt * 1e6 * _timeSpeed).round()),
      );

      if (_isConnected && _activeTarget != null) {
        final hz = AstronomyEngine.getHorizontal(
          target: _activeTarget!,
          latitudeDeg: _latDeg,
          longitudeDeg: _lonDeg,
          utcTime: _simUtcTime,
        );
        if (!hz.isAboveHorizon) {
          _noticeBanner =
              '${_activeTarget!.name} has set below the horizon. Choose another target.';
          _activeTarget = null;
          _targetAzDeg = null;
          _targetAltDeg = null;
          _mountState = MountState.idle;
          notifyListeners();
          return;
        }
        if (_mountState == MountState.slewing || _keepTracking) {
          _targetAzDeg = hz.azimuthDeg;
          _targetAltDeg = hz.altitudeDeg;
        }
      }

      if (_isConnected && _targetAzDeg != null && _targetAltDeg != null) {
        final dAz = AstronomyEngine.shortestAngleDelta(
          _currentAzDeg,
          _targetAzDeg!,
        );
        final dAlt = _targetAltDeg! - _currentAltDeg;
        final step = 18.0 * dt;

        final mvAz = dAz.abs() < step ? dAz : dAz.sign * step;
        final mvAlt = dAlt.abs() < step ? dAlt : dAlt.sign * step;

        _currentAzDeg = AstronomyEngine.normalizeDeg(_currentAzDeg + mvAz);
        _currentAltDeg = (_currentAltDeg + mvAlt).clamp(0.0, 90.0);

        final dist = math.sqrt(dAz * dAz + dAlt * dAlt);
        if (_mountState == MountState.slewing && dist < 0.08) {
          if (_activeTarget == null &&
              _targetAzDeg == 0.0 &&
              _targetAltDeg == 0.0) {
            _mountState = MountState.parked;
            _targetAzDeg = null;
            _targetAltDeg = null;
          } else {
            _mountState = _keepTracking ? MountState.tracking : MountState.idle;
          }
        }
      }

      notifyListeners();
    });
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    super.dispose();
  }
}
