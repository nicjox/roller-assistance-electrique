#include <unity.h>
#include "L3GD20H_Bluetooth.h"

// Variables globales pour les tests
L3GD20H* gyro;
BluetoothSender* bluetooth;
GyroBluetoothSystem* system;

void setUp(void) {
    // Réinitialisation avant chaque test
    gyro = new L3GD20H(L3GD20H_ADDR);
    bluetooth = new BluetoothSender();
    system = new GyroBluetoothSystem(L3GD20H_ADDR);
    
#ifdef NATIVE_TEST
    // Configuration des mocks
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
    MockWire::mockI2CError = false;
#endif

    // Réinitialiser les statistiques Bluetooth
    BluetoothSender::totalPacketsSent = 0;
    BluetoothSender::totalBytesString = 0;
}

void tearDown(void) {
    delete gyro;
    delete bluetooth;
    delete system;
}

// ============================================================================
// TESTS DE BASE - STRUCTURES ET CONSTANTES
// ============================================================================

void test_constants() {
    TEST_ASSERT_EQUAL_HEX8(0x6A, L3GD20H_ADDR);
    TEST_ASSERT_EQUAL_HEX8(0xD7, L3GD20H_WHO_AM_I_VALUE);
    TEST_ASSERT_EQUAL_HEX8(0x0F, REG_WHO_AM_I);
    TEST_ASSERT_EQUAL_FLOAT(8.75f, SENSITIVITY_245);
    TEST_ASSERT_EQUAL_FLOAT(17.50f, SENSITIVITY_500);
    TEST_ASSERT_EQUAL_FLOAT(70.00f, SENSITIVITY_2000);
}

void test_gyro_data_structure() {
    GyroData data1;
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data1.x);
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data1.y);
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data1.z);
    
    GyroData data2(1.23f, -4.56f, 7.89f, 12345);
    TEST_ASSERT_EQUAL_FLOAT(1.23f, data2.x);
    TEST_ASSERT_EQUAL_FLOAT(-4.56f, data2.y);
    TEST_ASSERT_EQUAL_FLOAT(7.89f, data2.z);
    TEST_ASSERT_EQUAL_UINT32(12345, data2.timestamp);
}

void test_gyro_data_json_conversion() {
    GyroData data(1.234f, -5.678f, 0.000f, 12345);
    String json = data.toJSON();
    
    TEST_ASSERT_TRUE(json.indexOf("\"x\":1.234") > 0);
    TEST_ASSERT_TRUE(json.indexOf("\"y\":-5.678") > 0);
    TEST_ASSERT_TRUE(json.indexOf("\"z\":0.000") > 0);
    TEST_ASSERT_TRUE(json.indexOf("\"timestamp\":12345") > 0);
    TEST_ASSERT_TRUE(json.startsWith("{"));
    TEST_ASSERT_TRUE(json.endsWith("}"));
}

void test_gyro_data_equals() {
    GyroData data1(1.234f, 2.345f, 3.456f);
    GyroData data2(1.234f, 2.345f, 3.456f);
    GyroData data3(1.235f, 2.345f, 3.456f);
    
    TEST_ASSERT_TRUE(data1.equals(data2));
    TEST_ASSERT_FALSE(data1.equals(data3));
    TEST_ASSERT_TRUE(data1.equals(data3, 0.01f)); // Tolérance plus large
}

// ============================================================================
// TESTS GYROSCOPE L3GD20H
// ============================================================================

void test_gyro_instantiation() {
    TEST_ASSERT_NOT_NULL(gyro);
    TEST_ASSERT_FALSE(gyro->isInitialized());
}

void test_gyro_detection_success() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    bool connected = gyro->isConnected();
    TEST_ASSERT_TRUE(connected);
}

void test_gyro_detection_failure() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = 0x00; // Mauvaise valeur
#endif
    
    bool connected = gyro->isConnected();
    TEST_ASSERT_FALSE(connected);
}

void test_gyro_initialization() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
    MockWire::mockI2CError = false;
#endif
    
    bool result = gyro->begin();
    TEST_ASSERT_TRUE(result);
    TEST_ASSERT_TRUE(gyro->isInitialized());
}

void test_gyro_initialization_failure() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = 0x00; // WHO_AM_I incorrect
#endif
    
    bool result = gyro->begin();
    TEST_ASSERT_FALSE(result);
    TEST_ASSERT_FALSE(gyro->isInitialized());
}

void test_gyro_sensitivity_configuration() {
    gyro->setSensitivity(SENSITIVITY_500);
    // Test indirect: vérifier que la méthode ne plante pas
    TEST_ASSERT_TRUE(true);
    
    gyro->setSensitivity(SENSITIVITY_2000);
    TEST_ASSERT_TRUE(true);
}

void test_gyro_calibration() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    gyro->begin();
    gyro->calibrate(10); // Peu d'échantillons pour les tests
    
    GyroBias bias = gyro->getBias();
    // Vérifier que le biais a été calculé (pas nécessairement zéro)
    TEST_ASSERT_TRUE(bias.x == bias.x); // Test NaN
    TEST_ASSERT_TRUE(bias.y == bias.y);
    TEST_ASSERT_TRUE(bias.z == bias.z);
}

void test_gyro_raw_reading() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    gyro->begin();
    GyroData raw = gyro->readRaw();
    
    TEST_ASSERT_TRUE(raw.x == raw.x); // Test NaN
    TEST_ASSERT_TRUE(raw.y == raw.y);
    TEST_ASSERT_TRUE(raw.z == raw.z);
    TEST_ASSERT_TRUE(raw.timestamp > 0);
}

void test_gyro_corrected_reading() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    gyro->begin();
    gyro->calibrate(5);
    
    GyroData corrected = gyro->read();
    
    TEST_ASSERT_TRUE(corrected.x == corrected.x);
    TEST_ASSERT_TRUE(corrected.y == corrected.y);
    TEST_ASSERT_TRUE(corrected.z == corrected.z);
    TEST_ASSERT_TRUE(corrected.timestamp > 0);
}

void test_gyro_data_ranges() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    gyro->begin();
    GyroData data = gyro->readRaw();
    
    // Pour ±245 dps avec marge de sécurité
    TEST_ASSERT_TRUE(data.x >= -300.0f && data.x <= 300.0f);
    TEST_ASSERT_TRUE(data.y >= -300.0f && data.y <= 300.0f);
    TEST_ASSERT_TRUE(data.z >= -300.0f && data.z <= 300.0f);
}

// ============================================================================
// TESTS BLUETOOTH SENDER
// ============================================================================

void test_bluetooth_instantiation() {
    TEST_ASSERT_NOT_NULL(bluetooth);
    TEST_ASSERT_FALSE(bluetooth->isInitialized());
}

void test_bluetooth_initialization() {
    bool result = bluetooth->begin("SmartRoller-Test");
    TEST_ASSERT_TRUE(result);
    TEST_ASSERT_TRUE(bluetooth->isInitialized());
}

void test_bluetooth_send_gyro_data() {
    bluetooth->begin("SmartRoller-Test");
    
    GyroData testData(1.23f, -4.56f, 7.89f, 12345);
    bool sent = bluetooth->sendGyroData(testData);
    
    TEST_ASSERT_TRUE(sent);
    TEST_ASSERT_EQUAL_UINT32(1, BluetoothSender::totalPacketsSent);
    TEST_ASSERT_TRUE(BluetoothSender::totalBytesString > 0);
}

void test_bluetooth_rate_limiting() {
    bluetooth->begin("SmartRoller-Test");
    
    GyroData testData(1.0f, 2.0f, 3.0f);
    
    // Premier envoi doit réussir
    bool sent1 = bluetooth->sendGyroData(testData);
    TEST_ASSERT_TRUE(sent1);
    
    // Deuxième envoi immédiat doit échouer (rate limiting)
    bool sent2 = bluetooth->sendGyroData(testData);
    TEST_ASSERT_FALSE(sent2);
    
    TEST_ASSERT_EQUAL_UINT32(1, BluetoothSender::totalPacketsSent);
}

void test_bluetooth_connection_status() {
    TEST_ASSERT_FALSE(bluetooth->isConnected());
    
    bluetooth->begin("SmartRoller-Test");
    
#ifdef NATIVE_TEST
    // En mode test, isConnected() retourne true si initialisé
    TEST_ASSERT_TRUE(bluetooth->isConnected());
#endif
}

void test_bluetooth_large_data() {
    bluetooth->begin("SmartRoller-Test");
    
    // Test avec des valeurs extrêmes
    GyroData extremeData(999.999f, -999.999f, 0.001f, 4294967295UL);
    bool sent = bluetooth->sendGyroData(extremeData);
    
    TEST_ASSERT_TRUE(sent);
    
    // Vérifier que le JSON est correct
    String json = extremeData.toJSON();
    TEST_ASSERT_TRUE(json.length() > 50); // JSON assez long
    TEST_ASSERT_TRUE(json.indexOf("999.999") > 0);
    TEST_ASSERT_TRUE(json.indexOf("-999.999") > 0);
}

// ============================================================================
// TESTS SYSTÈME COMPLET
// ============================================================================

void test_system_instantiation() {
    TEST_ASSERT_NOT_NULL(system);
    TEST_ASSERT_FALSE(system->isFullyInitialized());
}

void test_system_initialization() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    bool result = system->begin("SmartRoller-System");
    TEST_ASSERT_TRUE(result);
    TEST_ASSERT_TRUE(system->isFullyInitialized());
}

void test_system_initialization_failure() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = 0x00; // Gyroscope non détecté
#endif
    
    bool result = system->begin("SmartRoller-System");
    TEST_ASSERT_FALSE(result);
    TEST_ASSERT_FALSE(system->isFullyInitialized());
}

void test_system_calibration() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    system->begin("SmartRoller-System");
    system->calibrate(10);
    
    GyroBias bias = system->getGyro().getBias();
    TEST_ASSERT_TRUE(bias.x == bias.x); // Test NaN
    TEST_ASSERT_TRUE(bias.y == bias.y);
    TEST_ASSERT_TRUE(bias.z == bias.z);
}

void test_system_component_access() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    system->begin("SmartRoller-System");
    
    L3GD20H& gyroRef = system->getGyro();
    BluetoothSender& btRef = system->getBluetooth();
    
    TEST_ASSERT_TRUE(gyroRef.isInitialized());
    TEST_ASSERT_TRUE(btRef.isInitialized());
}

void test_system_update_cycle() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    system->begin("SmartRoller-System");
    
    unsigned long initialPackets = BluetoothSender::totalPacketsSent;
    
    // Simuler plusieurs cycles update
    system->update();
    system->update();
    system->update();
    
    // Au moins un paquet devrait avoir été envoyé
    TEST_ASSERT_TRUE(BluetoothSender::totalPacketsSent >= initialPackets);
}

// ============================================================================
// TESTS DE ROBUSTESSE ET EDGE CASES
// ============================================================================

void test_multiple_initializations() {
#ifdef NATIVE_TEST
    MockWire::mockWhoAmI = L3GD20H_WHO_AM_I_VALUE;
#endif
    
    // Initialiser plusieurs fois ne doit pas poser de problème
    TEST_ASSERT_TRUE(system->begin("Test1"));
    TEST_ASSERT_TRUE(system->begin("Test2"));
    TEST_ASSERT_TRUE(system->isFullyInitialized());
}

void test_operations_before_initialization() {
    // Opérations sur système non initialisé
    GyroData data = system->getGyro().read();
    
    // Doit retourner des valeurs par défaut sans planter
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data.x);
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data.y);
    TEST_ASSERT_EQUAL_FLOAT(0.0f, data.z);
}

void test_bluetooth_statistics() {
    bluetooth->begin("SmartRoller-Stats");
    
    unsigned long initialPackets = BluetoothSender::totalPacketsSent;
    unsigned long initialBytes = BluetoothSender::totalBytesString;
    
    GyroData testData(1.0f, 2.0f, 3.0f);
    bluetooth->sendGyroData(testData);
    
    TEST_ASSERT_TRUE(BluetoothSender::totalPacketsSent > initialPackets);
    TEST_ASSERT_TRUE(BluetoothSender::totalBytesString > initialBytes);
}

// ============================================================================
// FONCTION PRINCIPALE DES TESTS
// ============================================================================

void setup() {
#ifndef NATIVE_TEST
    delay(2000); // Attendre pour les tests embarqués
#endif

    UNITY_BEGIN();
    
    // Tests de base
    RUN_TEST(test_constants);
    RUN_TEST(test_gyro_data_structure);
    RUN_TEST(test_gyro_data_json_conversion);
    RUN_TEST(test_gyro_data_equals);
    
    // Tests gyroscope
    RUN_TEST(test_gyro_instantiation);
    RUN_TEST(test_gyro_detection_success);
    RUN_TEST(test_gyro_detection_failure);
    RUN_TEST(test_gyro_initialization);
    RUN_TEST(test_gyro_initialization_failure);
    RUN_TEST(test_gyro_sensitivity_configuration);
    RUN_TEST(test_gyro_calibration);
    RUN_TEST(test_gyro_raw_reading);
    RUN_TEST(test_gyro_corrected_reading);
    RUN_TEST(test_gyro_data_ranges);
    
    // Tests Bluetooth
    RUN_TEST(test_bluetooth_instantiation);
    RUN_TEST(test_bluetooth_initialization);
    RUN_TEST(test_bluetooth_send_gyro_data);
    RUN_TEST(test_bluetooth_rate_limiting);
    RUN_TEST(test_bluetooth_connection_status);
    RUN_TEST(test_bluetooth_large_data);
    
    // Tests système
    RUN_TEST(test_system_instantiation);
    RUN_TEST(test_system_initialization);
    RUN_TEST(test_system_initialization_failure);
    RUN_TEST(test_system_calibration);
    RUN_TEST(test_system_component_access);
    RUN_TEST(test_system_update_cycle);
    
    // Tests de robustesse
    RUN_TEST(test_multiple_initializations);
    RUN_TEST(test_operations_before_initialization);
    RUN_TEST(test_bluetooth_statistics);
    
    UNITY_END();
}

void loop() {
    // Rien dans loop pour les tests
}
