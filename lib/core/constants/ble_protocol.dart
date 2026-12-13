/// Nordic UART Service (NUS) BLE protocol constants for the Skykid ESP32 firmware.
class BleProtocol {
  const BleProtocol._();

  static const String serviceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const String rxCharacteristicUuid =
      '6e400002-b5a3-f393-e0a9-e50e24dcca9e';

  /// Formats `T,raDeg,decDeg,latDeg,lonDeg,unixSeconds` for ESP32 tracking.
  static String buildTrackCommand({
    required double raDeg,
    required double decDeg,
    required double latDeg,
    required double lonDeg,
    required DateTime utcTime,
  }) {
    final unixSec =
        (utcTime.toUtc().millisecondsSinceEpoch / 1000.0).toStringAsFixed(0);
    return 'T,${raDeg.toStringAsFixed(4)},${decDeg.toStringAsFixed(4)},'
        '${latDeg.toStringAsFixed(4)},${lonDeg.toStringAsFixed(4)},$unixSec';
  }

  /// Immediate stop command.
  static const String stopCommand = 'X';
}
