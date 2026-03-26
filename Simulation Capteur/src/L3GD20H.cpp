#include "L3GD20H.h"

#ifdef NATIVE_TEST
// Implémentation mock pour les tests
uint8_t MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
bool MockWire::mockI2CError = false;

void MockWire::begin(int sda, int scl) {}
void MockWire::setClock(uint32_t frequency) {}
void MockWire::beginTransmission(uint8_t address) {}
size_t MockWire::write(uint8_t data) { return 1; }
uint8_t MockWire::endTransmission(bool sendStop) { return mockI2CError ? 1 : 0; }
size_t MockWire::requestFrom(uint8_t address, size_t quantity) { return mockI2CError ? 0 : quantity; }
int MockWire::available() { return mockI2CError ? 0 : 1; }
int MockWire::read() { return mockWhoAmI; }

MockWire Wire;

void MockSerial::begin(unsigned long baud) {}
void MockSerial::println(const char* text) {}
void MockSerial::print(const char* text) {}
void MockSerial::print(float value, int digits) {}
void MockSerial::print(uint8_t value, int format) {}

MockSerial Serial;
#endif

L3GD20H::L3GD20H(uint8_t addr) : address(addr), sensitivity(SENSITIVITY_245) {
    bias.x = 0.0f;
    bias.y = 0.0f;
    bias.z = 0.0f;
}

bool L3GD20H::begin() {
#ifndef NATIVE_TEST
    Wire.begin(21, 22);
    Wire.setClock(400000);
#endif
    
    // Vérifier l'identité du capteur
    if (!isConnected()) {
        return false;
    }
    
    // Configuration du capteur
    writeRegister(REG_CTRL1, 0b00001111); // ODR 95Hz, tous axes actifs
    writeRegister(REG_CTRL4, 0b00000000); // ±245 dps
    
#ifndef NATIVE_TEST
    delay(100);
#endif
    return true;
}

bool L3GD20H::isConnected() {
    uint8_t whoAmI = readRegister(REG_WHO_AM_I);
    return (whoAmI == L3GD20H_WHO_AM_I_VALUE);
}

void L3GD20H::calibrate(int samples) {
    double sumX = 0, sumY = 0, sumZ = 0;
    
    for (int i = 0; i < samples; i++) {
        GyroData g = readRaw();
        sumX += g.x;
        sumY += g.y;
        sumZ += g.z;
#ifndef NATIVE_TEST
        delay(5);
#endif
    }
    
    bias.x = sumX / samples;
    bias.y = sumY / samples;
    bias.z = sumZ / samples;
}

GyroData L3GD20H::read() {
    GyroData raw = readRaw();
    GyroData corrected;
    corrected.x = raw.x - bias.x;
    corrected.y = raw.y - bias.y;
    corrected.z = raw.z - bias.z;
    return corrected;
}

GyroData L3GD20H::readRaw() {
    uint8_t rawData[6];
    readRegisters(REG_OUT_X_L, rawData, 6);
    
    int16_t rawX = (int16_t)(rawData[1] << 8 | rawData[0]);
    int16_t rawY = (int16_t)(rawData[3] << 8 | rawData[2]);
    int16_t rawZ = (int16_t)(rawData[5] << 8 | rawData[4]);
    
    GyroData gyro;
    gyro.x = rawX * sensitivity / 1000.0f;
    gyro.y = rawY * sensitivity / 1000.0f;
    gyro.z = rawZ * sensitivity / 1000.0f;
    
    return gyro;
}

void L3GD20H::setSensitivity(float sens) {
    sensitivity = sens;
}

GyroBias L3GD20H::getBias() {
    return bias;
}

void L3GD20H::writeRegister(uint8_t reg, uint8_t value) {
    Wire.beginTransmission(address);
    Wire.write(reg);
    Wire.write(value);
    Wire.endTransmission();
}

uint8_t L3GD20H::readRegister(uint8_t reg) {
    Wire.beginTransmission(address);
    Wire.write(reg);
    Wire.endTransmission(false);
    Wire.requestFrom(address, (uint8_t)1);
    return Wire.read();
}

void L3GD20H::readRegisters(uint8_t reg, uint8_t* buffer, uint8_t length) {
    Wire.beginTransmission(address);
    Wire.write(reg | 0x80); // Auto-increment
    Wire.endTransmission(false);
    Wire.requestFrom(address, length);
    
    for (uint8_t i = 0; i < length; i++) {
        buffer[i] = Wire.read();
    }
}
