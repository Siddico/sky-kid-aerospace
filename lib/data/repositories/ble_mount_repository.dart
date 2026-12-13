import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../core/constants/ble_protocol.dart';

/// Repository encapsulating Bluetooth Low Energy communication with the ESP32 mount.
class BleMountRepository {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _rxCharacteristic;

  BluetoothDevice? get connectedDevice => _device;
  bool get isHardwareConnected => _device != null && _rxCharacteristic != null;

  Future<bool> isSupported() async {
    try {
      return await FlutterBluePlus.isSupported;
    } catch (_) {
      return false;
    }
  }

  Stream<List<ScanResult>> scan({Duration timeout = const Duration(seconds: 6)}) {
    FlutterBluePlus.startScan(timeout: timeout);
    return FlutterBluePlus.scanResults;
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}
  }

  Future<void> connect(BluetoothDevice device) async {
    await device.connect(
      license: License.nonprofit,
      timeout: const Duration(seconds: 10),
    );
    final services = await device.discoverServices();
    BluetoothCharacteristic? rx;
    for (final s in services) {
      if (s.uuid.toString().toLowerCase() == BleProtocol.serviceUuid) {
        for (final c in s.characteristics) {
          if (c.uuid.toString().toLowerCase() ==
              BleProtocol.rxCharacteristicUuid) {
            rx = c;
            break;
          }
        }
      }
    }
    _device = device;
    _rxCharacteristic = rx;
  }

  Future<void> sendCommand(String command) async {
    final rx = _rxCharacteristic;
    if (rx == null) return;
    await rx.write(utf8.encode(command), withoutResponse: true);
  }

  Future<void> disconnect() async {
    try {
      await _device?.disconnect();
    } catch (_) {}
    _device = null;
    _rxCharacteristic = null;
  }
}
