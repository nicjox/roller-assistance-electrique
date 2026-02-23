#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

BLEServer *pServer = NULL;
BLECharacteristic * pTxCharacteristic;
bool deviceConnected = false;
bool oldDeviceConnected = false;
uint8_t txValue = 0;

// UUIDs pour le service UART (Nordic UART Service - Standard reconnu)
#define SERVICE_UUID           "6E400001-B5A3-F393-E0A9-E50E24DCCA9E" 
#define CHARACTERISTIC_UUID_RX "6E400002-B5A3-F393-E0A9-E50E24DCCA9E"
#define CHARACTERISTIC_UUID_TX "6E400003-B5A3-F393-E0A9-E50E24DCCA9E"

class MyServerCallbacks: public BLEServerCallbacks {
    void onConnect(BLEServer* pServer) {
      deviceConnected = true;
    };

    void onDisconnect(BLEServer* pServer) {
      deviceConnected = false;
    }
};

class MyCallbacks: public BLECharacteristicCallbacks {
    void onWrite(BLECharacteristic *pCharacteristic) {
      std::string rxValue = pCharacteristic->getValue();

      if (rxValue.length() > 0) {
        Serial.print("Reçu du téléphone : ");
        for (int i = 0; i < rxValue.length(); i++)
          Serial.print(rxValue[i]);
        Serial.println();
      }
    }
};

void setup() {
  Serial.begin(115200);

  // Création du device BLE
  BLEDevice::init("ESP32_BLE_Flutter");

  // Création du serveur
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  // Création du Service UART
  BLEService *pService = pServer->createService(SERVICE_UUID);

  // Création de la Caractéristique TX (Pour envoyer vers le tel)
  pTxCharacteristic = pService->createCharacteristic(
										CHARACTERISTIC_UUID_TX,
										BLECharacteristic::PROPERTY_NOTIFY
									);
  pTxCharacteristic->addDescriptor(new BLE2902());

  // Création de la Caractéristique RX (Pour recevoir du tel)
  BLECharacteristic * pRxCharacteristic = pService->createCharacteristic(
											 CHARACTERISTIC_UUID_RX,
											 BLECharacteristic::PROPERTY_WRITE
										 );
  pRxCharacteristic->setCallbacks(new MyCallbacks());

  // Démarrage du service
  pService->start();

  // Démarrage de l'annonce (Advertising) pour être visible
  pServer->getAdvertising()->start();
  Serial.println("L'ESP32 est prêt en mode BLE ! Scannez-le avec votre appli.");
}

void loop() {
  // Gestion de la déconnexion pour relancer l'annonce si besoin
  if (!deviceConnected && oldDeviceConnected) {
      delay(500); 
      pServer->startAdvertising(); 
      Serial.println("Prêt à se reconnecter");
      oldDeviceConnected = deviceConnected;
  }
  
  if (deviceConnected && !oldDeviceConnected) {
      oldDeviceConnected = deviceConnected;
  }
  
  // Exemple : Si vous tapez quelque chose dans le moniteur série PC, on l'envoie au téléphone
  if (Serial.available()) {
      String message = Serial.readStringUntil('\n');
      if (deviceConnected) {
          pTxCharacteristic->setValue((uint8_t*)message.c_str(), message.length());
          pTxCharacteristic->notify();
          Serial.println("Envoyé : " + message);
      }
  }
}