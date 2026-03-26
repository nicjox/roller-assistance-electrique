import 'package:flutter/foundation.dart';

/// Stocke en mémoire l'etat de connexion du peripherique BLE connecte
/// Stocke en mémoire l'etat de connexion du peripherique BLE connecte
class BatteryService {
  BatteryService._();
  static final BatteryService instance = BatteryService._();

  /// Indique si un périphérique BLE est actuellement connecté
  final ValueNotifier<bool> isConnected = ValueNotifier<bool>(false);

  /// Niveau de batterie (null si inconnu/non disponible)
  final ValueNotifier<int?> level = ValueNotifier<int?>(null);

  /// Nom (si disponible) du périphérique associé au niveau
  final ValueNotifier<String?> deviceName = ValueNotifier<String?>(null);

  void setConnected({String? name}) {
    isConnected.value = true;
    deviceName.value = name;
  }

  /// API conservée pour compatibilité avec les tests unitaires existants.
  void setBattery({required int? percent, String? name}) {
    level.value = percent;
    if (name != null) {
      deviceName.value = name;
    }
    isConnected.value = true;
  }

  void clear() {
    isConnected.value = false;
    deviceName.value = null;
  }
}
