import 'package:flutter/foundation.dart';

/// Stocke en mémoire le niveau de batterie du périphérique BLE connecté
class BatteryService {
  BatteryService._();
  static final BatteryService instance = BatteryService._();

  /// Pourcentage 0-100 du périphérique connecté (null si non disponible)
  final ValueNotifier<int?> level = ValueNotifier<int?>(null);

  /// Nom (si disponible) du périphérique associé au niveau
  final ValueNotifier<String?> deviceName = ValueNotifier<String?>(null);

  void setBattery({required int? percent, String? name}) {
    level.value = percent;
    deviceName.value = name;
  }

  void clear() {
    level.value = null;
    deviceName.value = null;
  }
}
