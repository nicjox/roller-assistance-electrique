/**
 * Tests unitaires – ESP32BluetoothApp.ino
 * Framework : AUnit (https://github.com/bxparks/AUnit)
 *
 * Installation :
 *   Arduino IDE → Library Manager → "AUnit"
 *
 * Fichier à placer dans :
 *   ESP32BluetoothApp_test/ESP32BluetoothApp_test.ino
 *
 * Ces tests valident la logique applicative extraite du sketch principal,
 * sans dépendre du matériel BLE réel (les callbacks BLE sont stubés).
 */

#include <AUnit.h>

// ──────────────────────────────────────────────────────────────────
// Stubs — reproduit les variables globales et la logique du sketch
// ──────────────────────────────────────────────────────────────────

bool deviceConnected = false;
bool oldDeviceConnected = false;

// UUIDs définis dans le sketch original
const char* SERVICE_UUID           = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
const char* CHARACTERISTIC_UUID_RX = "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";
const char* CHARACTERISTIC_UUID_TX = "6E400003-B5A3-F393-E0A9-E50E24DCCA9E";

// Reproduit la machine d'états de la loop() sans le BLE réel
struct LoopResult {
  bool advertisingRestarted;
  bool oldDeviceConnectedUpdated;
};

LoopResult simulateLoop(bool devConnected, bool oldDevConnected) {
  LoopResult r = {false, false};

  // Cas 1 : déconnexion détectée
  if (!devConnected && oldDevConnected) {
    r.advertisingRestarted = true;
    r.oldDeviceConnectedUpdated = true; // oldDeviceConnected = deviceConnected
  }
  // Cas 2 : connexion détectée
  else if (devConnected && !oldDevConnected) {
    r.oldDeviceConnectedUpdated = true;
  }

  return r;
}

// Reproduit la logique onWrite du callback RX
bool processRxValue(const std::string& value, std::string& outLog) {
  if (value.length() > 0) {
    outLog = "Reçu du téléphone : " + value;
    return true;
  }
  return false;
}

// ──────────────────────────────────────────────────────────────────
// Tests : machine d'états connexion / déconnexion
// ──────────────────────────────────────────────────────────────────

test(loop_reconnection_advertising) {
  // Quand le device se déconnecte, l'advertising doit reprendre
  LoopResult r = simulateLoop(false, true);
  assertTrue(r.advertisingRestarted);
  assertTrue(r.oldDeviceConnectedUpdated);
}

test(loop_new_connection_updates_old_flag) {
  // Quand un device se connecte pour la première fois, oldDeviceConnected se met à jour
  LoopResult r = simulateLoop(true, false);
  assertFalse(r.advertisingRestarted);
  assertTrue(r.oldDeviceConnectedUpdated);
}

test(loop_stable_connected_no_change) {
  // Device déjà connecté depuis le tour précédent → aucune action
  LoopResult r = simulateLoop(true, true);
  assertFalse(r.advertisingRestarted);
  assertFalse(r.oldDeviceConnectedUpdated);
}

test(loop_stable_disconnected_no_change) {
  // Device déjà déconnecté depuis le tour précédent → aucune action
  LoopResult r = simulateLoop(false, false);
  assertFalse(r.advertisingRestarted);
  assertFalse(r.oldDeviceConnectedUpdated);
}

// ──────────────────────────────────────────────────────────────────
// Tests : callback onWrite (réception depuis le téléphone)
// ──────────────────────────────────────────────────────────────────

test(onWrite_valeur_non_vide_loggee) {
  std::string log;
  bool result = processRxValue("hello", log);
  assertTrue(result);
  assertTrue(log.find("hello") != std::string::npos);
}

test(onWrite_valeur_vide_ignoree) {
  std::string log;
  bool result = processRxValue("", log);
  assertFalse(result);
  assertEqual(log.length(), (size_t)0);
}

test(onWrite_message_multicaractere) {
  std::string log;
  bool result = processRxValue("commande:start", log);
  assertTrue(result);
  assertTrue(log.find("commande:start") != std::string::npos);
}

test(onWrite_message_un_seul_octet) {
  std::string log;
  bool result = processRxValue("X", log);
  assertTrue(result);
}

// ──────────────────────────────────────────────────────────────────
// Tests : cohérence des UUIDs
// ──────────────────────────────────────────────────────────────────

test(uuid_service_format_valide) {
  // Un UUID BLE standard fait 36 caractères (8-4-4-4-12 avec tirets)
  assertEqual(strlen(SERVICE_UUID), (size_t)36);
}

test(uuid_rx_differents_de_tx) {
  // RX et TX doivent avoir des UUIDs distincts
  assertNotEqual(strcmp(CHARACTERISTIC_UUID_RX, CHARACTERISTIC_UUID_TX), 0);
}

test(uuid_rx_differents_du_service) {
  assertNotEqual(strcmp(CHARACTERISTIC_UUID_RX, SERVICE_UUID), 0);
}

test(uuid_tx_differents_du_service) {
  assertNotEqual(strcmp(CHARACTERISTIC_UUID_TX, SERVICE_UUID), 0);
}

// ──────────────────────────────────────────────────────────────────
// Setup & loop Arduino
// ──────────────────────────────────────────────────────────────────

void setup() {
  Serial.begin(115200);
  while (!Serial);  // Attendre le port série (utile sur certaines cartes)
}

void loop() {
  aunit::TestRunner::run();
}
