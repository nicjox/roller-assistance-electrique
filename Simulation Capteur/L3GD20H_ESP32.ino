// ============================================================
//  L3GD20H — Gyroscope 3 axes | ESP32 | Protocole I2C
//  Broches : SDA → GPIO21 | SCL → GPIO22
//  Adresse I2C : 0x6A (SDO sur GND) ou 0x6B (SDO sur 3.3V)
// ============================================================

#include <Wire.h>

// --- Adresse I2C ---
#define L3GD20H_ADDR    0x6A   // Changer en 0x6B si SDO est sur 3.3V

// --- Registres principaux du L3GD20H ---
#define REG_WHO_AM_I    0x0F
#define REG_CTRL1       0x20
#define REG_CTRL4       0x23
#define REG_STATUS      0x27
#define REG_OUT_X_L     0x28
#define REG_OUT_X_H     0x29
#define REG_OUT_Y_L     0x2A
#define REG_OUT_Y_H     0x2B
#define REG_OUT_Z_L     0x2C
#define REG_OUT_Z_H     0x2D

// --- Sensibilité ---
#define SENSITIVITY_245  8.75f
#define SENSITIVITY_500  17.50f
#define SENSITIVITY_2000 70.00f
#define SENSITIVITY SENSITIVITY_245

// ============================================================
//  Structs déclarés EN PREMIER (avant toute fonction)
// ============================================================

struct GyroData {
  float x;
  float y;
  float z;
};

struct GyroBias {
  float x, y, z;
};

// Variable globale du biais
GyroBias bias;

// ============================================================
//  Fonctions bas niveau I2C
// ============================================================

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

void readRegisters(uint8_t reg, uint8_t* buffer, uint8_t length) {
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(reg | 0x80);
  Wire.endTransmission(false);
  Wire.requestFrom(L3GD20H_ADDR, (int)length);
  for (uint8_t i = 0; i < length; i++) {
    buffer[i] = Wire.read();
  }
}

// ============================================================
//  Initialisation du capteur
// ============================================================

bool initL3GD20H() {
  uint8_t whoAmI = readRegister(REG_WHO_AM_I);
  if (whoAmI != 0xD7) {
    Serial.print("[ERREUR] WHO_AM_I = 0x");
    Serial.print(whoAmI, HEX);
    Serial.println(" (attendu : 0xD7). Verifiez le cablage.");
    return false;
  }
  Serial.println("[OK] Capteur L3GD20H detecte (WHO_AM_I = 0xD7)");

  // CTRL1 : ODR 95 Hz, tous les axes actifs, mode normal
  writeRegister(REG_CTRL1, 0b00001111);

  // CTRL4 : plage +/-245 dps
  writeRegister(REG_CTRL4, 0b00000000);

  delay(100);
  return true;
}

// ============================================================
//  Lecture des donnees gyroscopiques
// ============================================================

GyroData readGyro() {
  uint8_t raw[6];
  readRegisters(REG_OUT_X_L, raw, 6);

  int16_t rawX = (int16_t)(raw[1] << 8 | raw[0]);
  int16_t rawY = (int16_t)(raw[3] << 8 | raw[2]);
  int16_t rawZ = (int16_t)(raw[5] << 8 | raw[4]);

  GyroData g;
  g.x = rawX * SENSITIVITY / 1000.0f;
  g.y = rawY * SENSITIVITY / 1000.0f;
  g.z = rawZ * SENSITIVITY / 1000.0f;
  return g;
}

// ============================================================
//  Calibration
// ============================================================

GyroBias calibrate(int samples = 500) {
  Serial.println("Calibration en cours - gardez le capteur immobile...");
  double sumX = 0, sumY = 0, sumZ = 0;
  for (int i = 0; i < samples; i++) {
    GyroData g = readGyro();
    sumX += g.x;
    sumY += g.y;
    sumZ += g.z;
    delay(5);
  }
  GyroBias b;
  b.x = sumX / samples;
  b.y = sumY / samples;
  b.z = sumZ / samples;
  Serial.print("[Calibration OK] Biais X: ");
  Serial.print(b.x, 4);
  Serial.print("  Y: ");
  Serial.print(b.y, 4);
  Serial.print("  Z: ");
  Serial.println(b.z, 4);
  return b;
}

// ============================================================
//  Setup & Loop
// ============================================================

void setup() {
  Serial.begin(115200);
  delay(500);
  Serial.println("\n=== L3GD20H ESP32 - Demarrage ===");

  Wire.begin(21, 22);    // SDA = GPIO21, SCL = GPIO22
  Wire.setClock(400000); // I2C 400 kHz

  if (!initL3GD20H()) {
    Serial.println("Arret - capteur non trouve.");
    while (true) delay(1000);
  }

  bias = calibrate(500);
}

void loop() {
  GyroData g = readGyro();

  float gx = g.x - bias.x;
  float gy = g.y - bias.y;
  float gz = g.z - bias.z;

  Serial.print("Gyro [dps]  X: ");
  Serial.print(gx, 3);
  Serial.print("  Y: ");
  Serial.print(gy, 3);
  Serial.print("  Z: ");
  Serial.println(gz, 3);

  delay(500);
}
