import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class GyroReading {
  const GyroReading({required this.x, required this.y, required this.z});

  final double x;
  final double y;
  final double z;
}

class GyroService {
  static const String _uartServiceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const String _uartTxUuid = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';

  GyroService._();
  static final GyroService instance = GyroService._();

  final ValueNotifier<GyroReading?> reading = ValueNotifier<GyroReading?>(null);
  StreamSubscription<List<int>>? _gyroSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  BluetoothCharacteristic? _txCharacteristic;
  BluetoothDevice? _connectedDevice;

  BluetoothDevice? get connectedDevice => _connectedDevice;

  void setReading({required double x, required double y, required double z}) {
    reading.value = GyroReading(x: x, y: y, z: z);
  }

  void clear() {
    reading.value = null;
  }

  Future<bool> startForDevice(BluetoothDevice device) async {
    await stop();
    _connectedDevice = device;
    _watchConnection(device);

    final services = await device.discoverServices();
    BluetoothCharacteristic? txCharacteristic;

    for (final service in services) {
      if (service.uuid.toString().toLowerCase() == _uartServiceUuid) {
        for (final characteristic in service.characteristics) {
          if (characteristic.uuid.toString().toLowerCase() == _uartTxUuid) {
            txCharacteristic = characteristic;
            break;
          }
        }
      }
      if (txCharacteristic != null) {
        break;
      }
    }

    if (txCharacteristic == null) {
      clear();
      return false;
    }

    _txCharacteristic = txCharacteristic;
    await txCharacteristic.setNotifyValue(true);
    _gyroSubscription = txCharacteristic.onValueReceived.listen(_handlePayload);
    return true;
  }

  void _watchConnection(BluetoothDevice device) {
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        clear();
        stop();
      }
    });
  }

  void _handlePayload(List<int> data) {
    if (data.isEmpty) {
      return;
    }

    final payload = utf8.decode(data, allowMalformed: true).trim();
    final parts = payload.split(',');
    if (parts.length < 3) {
      return;
    }

    final x = double.tryParse(parts[0]);
    final y = double.tryParse(parts[1]);
    final z = double.tryParse(parts[2]);
    if (x == null || y == null || z == null) {
      return;
    }

    setReading(x: x, y: y, z: z);
  }

  Future<void> stop() async {
    try {
      if (_txCharacteristic != null) {
        await _txCharacteristic!.setNotifyValue(false);
      }
    } catch (_) {
      // Ignore notify teardown errors when device is already disconnected.
    }
    await _gyroSubscription?.cancel();
    _gyroSubscription = null;
    await _connectionStateSubscription?.cancel();
    _connectionStateSubscription = null;
    _txCharacteristic = null;
    _connectedDevice = null;
  }
}
