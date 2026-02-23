#include <BLEDevice.h>

static BLEAddress remoteAddress("c5:82:ca:d3:18:ac");

const int motorLeftPin = 2; 
const int motorRightPin = 4; 

// Paramètres de vitesse
int currentSpeed = 0;      
const int speedStep = 25; 
const int maxSpeed = 255;

// Anti-rebond (Pour éviter qu'un seul clic n'accélère de 100% d'un coup)
unsigned long lastActionTime = 0;
const int debounceDelay = 250;

// Variables Bluetooth
BLEClient* pClient  = NULL;
bool connected = false;
static BLEUUID serviceUUID("1812");
static BLEUUID charUUID("2a4d");

// GESTION DES MOTEURS
void updateMotors() {
  // Sécurités logicielles
  if (currentSpeed < 0) currentSpeed = 0;
  if (currentSpeed > maxSpeed) currentSpeed = maxSpeed;

  analogWrite(motorLeftPin, currentSpeed);
  //analogWrite(motorRightPin, currentSpeed);

  Serial.print("VITESSE ACTUELLE : ");
  Serial.print(currentSpeed);
  Serial.println(" / 255");
}

static void notifyCallback(
  BLERemoteCharacteristic* pBLERemoteCharacteristic,
  uint8_t* pData,
  size_t length,
  bool isNotify) {

  if (length < 4) return;
  if (millis() - lastActionTime < debounceDelay) return;

  // 1. DÉTECTION DU BOUTON "HAUT" (Accélérer)
  if (pData[3] == 32) {
      currentSpeed += speedStep;
      Serial.println(">>> ACTION : ACCÉLÉRER");
      updateMotors();
      lastActionTime = millis();
  }

  // 2. DÉTECTION DU BOUTON "BAS" (Ralentir)
  else if (pData[3] == 200) {
      currentSpeed -= speedStep;
      Serial.println(">>> ACTION : RALENTIR");
      updateMotors();
      lastActionTime = millis();
  }

  // 3. DÉTECTION DU BOUTON "CENTRE" (Freiner)
  else if (pData[1] == 44 && pData[3] == 244) {
      currentSpeed = 0;
      Serial.println(">>> ACTION : FREINER");
      updateMotors();
      lastActionTime = millis();
  }
}

// GESTION CONNEXION
bool connectToRemote() {
    Serial.print("Connexion à ");
    Serial.println(remoteAddress.toString().c_str());

    BLEClient* pClient = BLEDevice::createClient();
    if (!pClient->connect(remoteAddress)) {
       Serial.println("Échec connexion.");
       return false;
    }
    Serial.println("Connecté !");

    BLERemoteService* pRemoteService = pClient->getService(serviceUUID);
    if (pRemoteService == nullptr) return false;

    // On cherche la caractéristique de notification
    auto* pCharacteristics = pRemoteService->getCharacteristics();
    for (auto& entry : *pCharacteristics) {
        BLERemoteCharacteristic* pChar = entry.second;
        if (pChar->getUUID().toString() == charUUID.toString() && pChar->canNotify()) {
            pChar->registerForNotify(notifyCallback);
            return true;
        }
    }
    return false;
}

void setup() {
  Serial.begin(115200);
  pinMode(motorLeftPin, OUTPUT);
  //pinMode(motorRightPin, OUTPUT);
  
  updateMotors(); // Sécurité

  BLEDevice::init("ESP32_Roller");
  Serial.println("Démarrage... Allumez la bague !");
  
  connectToRemote();
}

void loop() {
  // Sécurité en cas de perte de connexion
  if (!connected && currentSpeed > 0) {
    //currentSpeed = 0;
    //pdateMotors();
  }
  
  // Reconnexion automatique
  if (!connected) {
    //connectToRemote();
    //delay(1000);
  }
  delay(100);
}