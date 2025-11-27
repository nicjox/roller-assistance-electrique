#include <Wire.h>

#define L3GD20H_ADDR 0x6B

#define CTRL_REG1 0x20
#define CTRL_REG4 0x23
#define OUT_X_L  0x28

void writeRegister(uint8_t reg, uint8_t value) {
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(reg);
  Wire.write(value);
  Wire.endTransmission();
}

uint8_t readRegister(uint8_t reg) {
  Wire.beginTransmission(L3GD20H_ADDR);
  Wire.write(reg);
  Wire.endTransmission();

  Wire.requestFrom(L3GD20H_ADDR, 1);
  return Wire.read();
}

int16_t readAxis(uint8_t regLow) {
  uint8_t low = readRegister(regLow);
  uint8_t high = readRegister(regLow + 1);
  return (int16_t)(high << 8 | low);
}

void setup() {
  Serial.begin(115200);
  Wire.begin(21, 22);

  writeRegister(CTRL_REG1, 0x0F); 
  writeRegister(CTRL_REG4, 0x10); 
}

void loop() {
  int16_t gx = readAxis(OUT_X_L);
  int16_t gy = readAxis(OUT_X_L + 2);
  int16_t gz = readAxis(OUT_X_L + 4);

  Serial.print("GX: "); Serial.print(gx);
  Serial.print(" GY: "); Serial.print(gy);
  Serial.print(" GZ: "); Serial.println(gz);

  delay(100);
}
