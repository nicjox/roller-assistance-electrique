import 'package:flutter/foundation.dart';

/// Stocke en mémoire l'etat de connexion du peripherique BLE connecte
class BatteryService {
  BatteryService._();
  static final BatteryService instance = BatteryService._();

  /// Indique si un périphérique BLE est actuellement connecté
  final ValueNotifier<bool> isConnected = ValueNotifier<bool>(false);

  /// Nom (si disponible) du périphérique associé au niveau
  final ValueNotifier<String?> deviceName = ValueNotifier<String?>(null);

  void setConnected({String? name}) {
    isConnected.value = true;
    deviceName.value = name;
  }

  void clear() {
    isConnected.value = false;
    deviceName.value = null;
  }
}
