# Smart Roller — Guide des tests

## Structure des fichiers

```
flutter_tests/
  test/
    unit/
      battery_service_test.dart       → Tests unitaires BatteryService
      signal_strength_test.dart       → Tests unitaires _getSignalStrength()
      trajet_logic_test.dart          → Tests unitaires calcul batterie/validation TrajetPage
    widget/
      main_navigation_test.dart       → Widget tests MainNavigation + StatPage
      sav_bluetooth_test.dart         → Widget tests SavPage + BluetoothScanPage
    integration/
      app_integration_test.dart       → Tests d'intégration bout-en-bout

arduino_tests/
  ESP32BluetoothApp_test/
    ESP32BluetoothApp_test.ino        → Tests unitaires sketch serveur BLE
  ESP32BluetoothRemote_test/
    ESP32BluetoothRemote_test.ino     → Tests unitaires sketch télécommande BLE
```

---

## Tests Flutter

### Prérequis
```yaml
# pubspec.yaml — ajouter dans dev_dependencies :
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

### Lancer les tests unitaires et widget
```bash
flutter test test/unit/
flutter test test/widget/
# Ou tout en une commande :
flutter test
```

### Lancer les tests d'intégration (sur un vrai device ou émulateur)
```bash
flutter test integration_test/app_integration_test.dart
# ou
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=test/integration/app_integration_test.dart
```

### Couverture de code
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## Tests Arduino / ESP32

### Prérequis
1. Installer la bibliothèque **AUnit** via Arduino IDE :
   `Sketch → Include Library → Manage Libraries → rechercher "AUnit"`
2. Ouvrir le fichier `.ino` correspondant dans Arduino IDE
3. Sélectionner la carte **ESP32 Dev Module**

### Lancer les tests
1. Compiler & Uploader le sketch de test sur l'ESP32
2. Ouvrir le **Moniteur Série** à **115200 baud**
3. Les résultats s'affichent automatiquement :

```
TestRunner started on 20 test(s).
Test ESP32BluetoothRemote_test.ino:notify_bouton_haut_accelere passed.
Test ESP32BluetoothRemote_test.ino:notify_bouton_bas_ralentit passed.
...
TestRunner duration: 0.123 seconds.
TestRunner summary: 19 passed, 0 failed, 0 skipped, 0 timed out, out of 20 test(s).
```

### Alternative sans hardware — simulation desktop
Pour des tests sans ESP32 physique, utiliser **arduino-cli** avec un stub natif :
```bash
# Compiler pour vérification syntaxique uniquement
arduino-cli compile --fqbn esp32:esp32:esp32 ESP32BluetoothRemote_test/
```

---

## Bug connu identifié par les tests

| Fichier | Ligne | Bug | Correction |
|---------|-------|-----|------------|
| `ESP32BluetoothRemote.ino` | 113 | `pdateMotors()` | `updateMotors()` |

Ce bug empêche l'arrêt d'urgence des moteurs en cas de perte de connexion BLE.
Le test `bug_pdateMotors_faute_frappe_doit_etre_corrigee` documente ce problème.

---

## Récapitulatif des cas de test

| Catégorie | Fichier | Cas |
|-----------|---------|-----|
| Unitaire Flutter | battery_service_test | 9 |
| Unitaire Flutter | signal_strength_test | 13 |
| Unitaire Flutter | trajet_logic_test | 14 |
| Widget Flutter | main_navigation_test | 10 |
| Widget Flutter | sav_bluetooth_test | 11 |
| Intégration Flutter | app_integration_test | 6 |
| Unitaire Arduino | ESP32BluetoothApp_test | 11 |
| Unitaire Arduino | ESP32BluetoothRemote_test | 18 |
| **Total** | | **92 cas** |
