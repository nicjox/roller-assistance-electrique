#include "L3GD20H.h"

L3GD20H gyro(L3GD20H_ADDR);

void setup() {
    Serial.begin(115200);
    delay(500);
    Serial.println("\n=== L3GD20H ESP32 - Demarrage ===");

    if (!gyro.begin()) {
        Serial.println("[ERREUR] Capteur L3GD20H non detecte");
        while (true) delay(1000);
    }
    
    Serial.println("[OK] Capteur L3GD20H detecte");
    
    // Calibration
    Serial.println("Calibration en cours - gardez le capteur immobile...");
    gyro.calibrate(500);
    
    GyroBias bias = gyro.getBias();
    Serial.print("[Calibration OK] Biais X: ");
    Serial.print(bias.x, 4);
    Serial.print("  Y: ");
    Serial.print(bias.y, 4);
    Serial.print("  Z: ");
    Serial.println(bias.z, 4);
}

void loop() {
    GyroData g = gyro.read();
    
    Serial.print("Gyro [dps]  X: ");
    Serial.print(g.x, 3);
    Serial.print("  Y: ");
    Serial.print(g.y, 3);
    Serial.print("  Z: ");
    Serial.println(g.z, 3);
    
    delay(50);
}
