#ifndef L3GD20H_H
#define L3GD20H_H

#ifdef NATIVE_TEST
    #include <stdint.h>
    #include <stdbool.h>
    // Mock pour les tests natifs
    class MockWire {
    public:
        static void begin(int sda = -1, int scl = -1);
        static void setClock(uint32_t frequency);
        static void beginTransmission(uint8_t address);
        static size_t write(uint8_t data);
        static uint8_t endTransmission(bool sendStop = true);
        static size_t requestFrom(uint8_t address, size_t quantity);
        static int available();
        static int read();
        static uint8_t mockWhoAmI;
        static bool mockI2CError;
    };
    extern MockWire Wire;
    
    class MockSerial {
    public:
        static void begin(unsigned long baud);
        static void println(const char* text);
        static void print(const char* text);
        static void print(float value, int digits = 2);
        static void print(uint8_t value, int format = 10);
    };
    extern MockSerial Serial;
    
    #define delay(ms) // No delay in tests
#else
    #include <Arduino.h>
    #include <Wire.h>
#endif

// Registres du L3GD20H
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

// Constantes
#define L3GD20H_WHO_AM_I_VALUE  0xD7
#define SENSITIVITY_245         8.75f
#define SENSITIVITY_500         17.50f
#define SENSITIVITY_2000        70.00f

#ifndef L3GD20H_ADDR
#define L3GD20H_ADDR    0x6A
#endif

// Structures de données
struct GyroData {
    float x;
    float y;
    float z;
};

struct GyroBias {
    float x, y, z;
};

// Classe pour le capteur L3GD20H
class L3GD20H {
private:
    uint8_t address;
    float sensitivity;
    GyroBias bias;
    
public:
    L3GD20H(uint8_t addr = L3GD20H_ADDR);
    
    // Méthodes publiques
    bool begin();
    bool isConnected();
    void calibrate(int samples = 500);
    GyroData read();
    GyroData readRaw();
    void setSensitivity(float sens);
    GyroBias getBias();
    
    // Méthodes I2C bas niveau
    void writeRegister(uint8_t reg, uint8_t value);
    uint8_t readRegister(uint8_t reg);
    void readRegisters(uint8_t reg, uint8_t* buffer, uint8_t length);
};

#endif // L3GD20H_H
