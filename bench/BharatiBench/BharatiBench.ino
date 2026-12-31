#include <Arduino.h>
#include <BLEDevice.h>
#include <BLE2902.h>
#include <atomic>
#include "Telemetry.h"

// Select 1 after confirming the MAX30102 and MPU6050 modules and their wiring.
#ifndef BHARATI_REAL_SENSORS
#define BHARATI_REAL_SENSORS 0
#endif

// Enable only while capturing a USB optical trace on the bench.
#ifndef BHARATI_LOG_RAW_IR
#define BHARATI_LOG_RAW_IR 0
#endif

#ifndef BHARATI_SENSOR_BLE
#define BHARATI_SENSOR_BLE 0
#endif

#ifndef BHARATI_BAROMETER
#define BHARATI_BAROMETER 0
#endif

// Optionally define to a free, board-safe GPIO wired to an active-low,
// 3.3 V compatible charger status output. Open drain needs a pull-up.
#ifndef BHARATI_CHARGE_STATUS_PIN
#define BHARATI_CHARGE_STATUS_PIN -1
#endif

#if BHARATI_REAL_SENSORS
#include "Sensors.h"
#include "ExtraSensors.h"
ExtraSensors extras;
Sensors sensors;
#endif

BLECharacteristic* telemetry;
std::atomic<bool> connected{false};
std::atomic<bool> restartAdvertising{false};

std::atomic<bool> syncRequested{false};
std::atomic<bool> subscribed{false};
constexpr unsigned HISTORY_CAPACITY = 120;
constexpr uint32_t SUMMARY_INTERVAL_MS = 30000;
Reading history[HISTORY_CAPACITY];
unsigned historyHead = 0;
unsigned historyCount = 0;

void cacheSummary(const Reading& reading) {
  if (historyCount == HISTORY_CAPACITY) {
    historyHead = (historyHead + 1) % HISTORY_CAPACITY;
    --historyCount;
  }
  history[(historyHead + historyCount++) % HISTORY_CAPACITY] = reading;
}

void notifyReading(const Reading& reading, bool replay) {
  uint8_t packet[PACKET_BYTES];
  encode(reading, packet, replay);
  telemetry->setValue(packet, sizeof(packet));
  telemetry->notify();
}

class SyncCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic*) override { syncRequested = true; }
};

class ConnectionCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer*) override { connected = true; }
  void onDisconnect(BLEServer*) override {
    subscribed = false;
    syncRequested = false;
    connected = false;
    restartAdvertising = true;
  }
};

void setup() {
  Serial.begin(115200);
  #if BHARATI_REAL_SENSORS
  #if BHARATI_CHARGE_STATUS_PIN >= 0
  pinMode(BHARATI_CHARGE_STATUS_PIN, INPUT_PULLUP);
  #endif
  sensors.begin();
  extras.begin();
  #endif
  BLEDevice::init("BHARATI Bench");
  auto* server = BLEDevice::createServer();
  server->setCallbacks(new ConnectionCallbacks());
  auto* service = server->createService(SERVICE_ID);
  telemetry = service->createCharacteristic(DATA_ID, BLECharacteristic::PROPERTY_NOTIFY);
  telemetry->addDescriptor(new BLE2902());
  auto* sync = service->createCharacteristic(SYNC_ID, BLECharacteristic::PROPERTY_WRITE);
  sync->setCallbacks(new SyncCallbacks());
  service->start();
  auto* advertising = BLEDevice::getAdvertising();
  advertising->addServiceUUID(SERVICE_ID);
  advertising->start();
}

void loop() {
  if (restartAdvertising.exchange(false)) BLEDevice::startAdvertising();

  static uint32_t lastPublish = 0, lastSummary = 0, lastReplay = 0;
  const bool online = connected.load();
  if (syncRequested.exchange(false) && online) subscribed = true;
  const bool canSend = online && subscribed.load();
  const uint32_t now = millis();
  #if BHARATI_REAL_SENSORS
  sensors.poll(now);
  #endif
  if (canSend && historyCount && now - lastReplay >= 150) {
    lastReplay = now;
    notifyReading(history[historyHead], true);
    historyHead = (historyHead + 1) % HISTORY_CAPACITY;
    --historyCount;
  }
  if (now - lastPublish < 1000) {
    delay(2);
    return;
  }
  lastPublish = now;

  #if BHARATI_REAL_SENSORS
  Reading reading = sensors.reading(now);
  extras.sample(reading);
  #if BHARATI_CHARGE_STATUS_PIN >= 0
  reading.chargeStatusKnown = true;
  reading.charging = digitalRead(BHARATI_CHARGE_STATUS_PIN) == LOW;
  if (reading.charging) reading.wristCentiC = INT16_MIN;
  #endif
  #else
  const Reading reading = demoReading(now);
  #endif
  const bool summaryDue = now - lastSummary >= SUMMARY_INTERVAL_MS;
  if (summaryDue) lastSummary = now;
  static bool lastCharging = false;
  const bool chargeChanged = reading.charging != lastCharging;
  lastCharging = reading.charging;
  if (reading.simulated || BHARATI_SENSOR_BLE) {
    if (canSend && (reading.simulated || reading.moving || summaryDue || chargeChanged)) {
      notifyReading(reading, false);
    } else if (!canSend && summaryDue) {
      cacheSummary(reading);
    }
  }
  Serial.printf("%s ms=%lu steps=%lu pulse=%u acceleration_mg=%u moving=%u wrist_centi_c=%d battery_permille=%u pressure_deci_hpa=%u\n",
                reading.simulated ? "SIMULATED" : "SENSOR",
                static_cast<unsigned long>(reading.uptimeMs),
                static_cast<unsigned long>(reading.steps),
                unsigned(reading.pulseBpm), unsigned(reading.accelerationMg),
                unsigned(reading.moving), int(reading.wristCentiC),
                unsigned(reading.batteryPermille), unsigned(reading.pressureDeciHpa));
}
