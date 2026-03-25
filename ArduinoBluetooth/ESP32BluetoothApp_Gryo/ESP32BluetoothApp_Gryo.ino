#include <Wire.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// --- Configuration L3GD20H ---
#define L3GD20H_ADDR    0x6A
#define REG_WHO_AM_I    0x0F
#define REG_CTRL1       0x20
#define REG_CTRL4       0x23
#define REG_OUT_X_L     0x28
#define SENSITIVITY     8.75f 

struct GyroData { float x, y, z; };
struct GyroBias { float x, y, z; };
GyroBias bias;

// --- Configuration BLE (UUIDs UART Standard) ---
BLEServer *pServer = NULL;
BLECharacteristic *pTxCharacteristic;
bool deviceConnected = false;
bool oldDeviceConnected = false;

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

// --- CORRECTION ICI : Utilisation de String au lieu de std::string ---
class MyCallbacks: public BLECharacteristicCallbacks {
    void onWrite(BLECharacteristic *pCharacteristic) {
      String rxValue = pCharacteristic->getValue(); // Correction du type
      if (rxValue.length() > 0) {
        Serial.print("Reçu du téléphone : ");
        Serial.println(rxValue);
      }
    }
};

// --- Fonctions I2C ---
void writeRegister(uint8_t reg, uint8_t value) {
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(reg);
  Wire.write(value);
  Wire.endTransmission();
}

uint8_t readRegister(uint8_t reg) {
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(reg);
  Wire.endTransmission(false);
  Wire.requestFrom(L3GD20H_ADDR, 1);
  return Wire.read();
}

GyroData readGyro() {
  uint8_t raw[6];
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(REG_OUT_X_L | 0x80);
  Wire.endTransmission(false);
  Wire.requestFrom(L3GD20H_ADDR, 6);
  for (int i = 0; i < 6; i++) raw[i] = Wire.read();

  int16_t rx = (int16_t)(raw[1] << 8 | raw[0]);
  int16_t ry = (int16_t)(raw[3] << 8 | raw[2]);
  int16_t rz = (int16_t)(raw[5] << 8 | raw[4]);

  GyroData g;
  g.x = rx * SENSITIVITY / 1000.0f;
  g.y = ry * SENSITIVITY / 1000.0f;
  g.z = rz * SENSITIVITY / 1000.0f;
  return g;
}

void setup() {
  Serial.begin(115200);
  Wire.begin(21, 22);
  Wire.setClock(400000);

  if (readRegister(REG_WHO_AM_I) != 0xD7) {
    Serial.println("Erreur: L3GD20H non détecté.");
    while (1);
  }

  writeRegister(REG_CTRL1, 0x0F); 
  writeRegister(REG_CTRL4, 0x00); 

  // Calibration
  double sx=0, sy=0, sz=0;
  for(int i=0; i<200; i++) {
    GyroData d = readGyro();
    sx += d.x; sy += d.y; sz += d.z;
    delay(5);
  }
  bias = { (float)(sx/200), (float)(sy/200), (float)(sz/200) };

  // Initialisation BLE
  BLEDevice::init("ESP32_Gyro_App");
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  BLEService *pService = pServer->createService(SERVICE_UUID);

  pTxCharacteristic = pService->createCharacteristic(
                        CHARACTERISTIC_UUID_TX,
                        BLECharacteristic::PROPERTY_NOTIFY
                      );
  pTxCharacteristic->addDescriptor(new BLE2902());

  BLECharacteristic *pRxCharacteristic = pService->createCharacteristic(
                                           CHARACTERISTIC_UUID_RX,
                                           BLECharacteristic::PROPERTY_WRITE
                                         );
  pRxCharacteristic->setCallbacks(new MyCallbacks());

  pService->start();
  pServer->getAdvertising()->start();
  Serial.println("BLE prêt !");
}

void loop() {
  if (deviceConnected) {
    GyroData g = readGyro();
    String dataStr = String(g.x - bias.x, 2) + "," + 
                     String(g.y - bias.y, 2) + "," + 
                     String(g.z - bias.z, 2);
    
    pTxCharacteristic->setValue(dataStr.c_str());
    pTxCharacteristic->notify();
    
    Serial.println(dataStr);
    delay(100); 
  }

  if (!deviceConnected && oldDeviceConnected) {
    delay(500);
    pServer->startAdvertising();
    oldDeviceConnected = deviceConnected;
  }
  if (deviceConnected && !oldDeviceConnected) {
    oldDeviceConnected = deviceConnected;
  }
}